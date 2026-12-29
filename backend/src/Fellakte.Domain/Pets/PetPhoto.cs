using Fellakte.Domain.Common;

namespace Fellakte.Domain.Pets;

/// <summary>A picture of a pet. It never changes: a new picture is a new photo.</summary>
public sealed class PetPhoto
{
    private PetPhoto(Guid id, Guid petId, byte[] content, string contentType)
    {
        Id = id;
        PetId = petId;
        Content = content;
        ContentType = contentType;
    }

    public Guid Id { get; }
    public Guid PetId { get; }
    public byte[] Content { get; }
    public string ContentType { get; }

    /// <exception cref="ValidationException">The content is too large or not a supported picture.</exception>
    public static PetPhoto Create(Guid petId, byte[] content) =>
        new(Guid.CreateVersion7(), petId, content, Picture.Validate(content));
}
