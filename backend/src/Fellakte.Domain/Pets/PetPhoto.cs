using Fellakte.Domain.Common;

namespace Fellakte.Domain.Pets;

/// <summary>A picture of a pet. It never changes: a new picture is a new photo.</summary>
public sealed class PetPhoto
{
    public const int MaxBytes = 5 * 1024 * 1024;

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
    public static PetPhoto Create(Guid petId, byte[] content)
    {
        var errors = new ValidationErrors();
        var contentType = DetectContentType(content);

        if (content.Length > MaxBytes)
        {
            errors.Add("photo", $"Photo must not be larger than {MaxBytes / 1024 / 1024} MB.");
        }
        else if (contentType is null)
        {
            errors.Add("photo", "Photo must be a JPEG, PNG or WebP picture.");
        }

        errors.ThrowIfAny();

        return new PetPhoto(Guid.CreateVersion7(), petId, content, contentType!);
    }

    /// <summary>Looks at the content itself, because the type named by the sender could be wrong.</summary>
    private static string? DetectContentType(ReadOnlySpan<byte> content) =>
        content.StartsWith((ReadOnlySpan<byte>)[0xFF, 0xD8, 0xFF]) ? "image/jpeg"
        : content.StartsWith((ReadOnlySpan<byte>)[0x89, (byte)'P', (byte)'N', (byte)'G', 0x0D, 0x0A, 0x1A, 0x0A]) ? "image/png"
        : content.Length >= 12 && content.StartsWith("RIFF"u8) && content[8..].StartsWith("WEBP"u8) ? "image/webp"
        : null;
}
