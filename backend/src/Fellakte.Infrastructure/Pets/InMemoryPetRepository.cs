using System.Collections.Concurrent;
using Fellakte.Application.Pets;
using Fellakte.Domain.Pets;

namespace Fellakte.Infrastructure.Pets;

/// <summary>Keeps pets until the process stops. To be replaced by PostgreSQL.</summary>
public sealed class InMemoryPetRepository : IPetRepository
{
    private readonly ConcurrentDictionary<Guid, Pet> _pets = new();

    public Task<IReadOnlyList<Pet>> ListAsync(CancellationToken cancellationToken) =>
        Task.FromResult<IReadOnlyList<Pet>>(
            [.. _pets.Values.OrderBy(pet => pet.Name, StringComparer.OrdinalIgnoreCase)]);

    public Task<Pet?> FindAsync(Guid id, CancellationToken cancellationToken) =>
        Task.FromResult(_pets.GetValueOrDefault(id));

    public Task AddAsync(Pet pet, CancellationToken cancellationToken)
    {
        _pets[pet.Id] = pet;
        return Task.CompletedTask;
    }

    // Callers change the stored instance itself, so there is nothing left to write.
    public Task UpdateAsync(Pet pet, CancellationToken cancellationToken) => Task.CompletedTask;

    public Task<bool> DeleteAsync(Guid id, CancellationToken cancellationToken) =>
        Task.FromResult(_pets.TryRemove(id, out _));
}
