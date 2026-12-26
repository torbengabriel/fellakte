using Fellakte.Domain.Pets;

namespace Fellakte.Application.Pets;

public sealed class PetService(IPetRepository repository, TimeProvider clock) : IPetService
{
    private DateOnly Today => DateOnly.FromDateTime(clock.GetUtcNow().UtcDateTime);

    public Task<IReadOnlyList<Pet>> ListAsync(CancellationToken cancellationToken) =>
        repository.ListAsync(cancellationToken);

    public Task<Pet?> FindAsync(Guid id, CancellationToken cancellationToken) =>
        repository.FindAsync(id, cancellationToken);

    public async Task<Pet> CreateAsync(PetDetails details, CancellationToken cancellationToken)
    {
        var pet = Pet.Create(details, Today);
        await repository.AddAsync(pet, cancellationToken);
        return pet;
    }

    public async Task<Pet?> UpdateAsync(Guid id, PetDetails details, CancellationToken cancellationToken)
    {
        var pet = await repository.FindAsync(id, cancellationToken);
        if (pet is null)
        {
            return null;
        }

        pet.Update(details, Today);
        await repository.UpdateAsync(pet, cancellationToken);
        return pet;
    }

    public Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken) =>
        repository.DeleteAsync(id, cancellationToken);
}
