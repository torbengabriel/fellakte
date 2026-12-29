using Fellakte.Domain.Common;
using Fellakte.Domain.Pets;

namespace Fellakte.UnitTests.Pets;

public class PetPhotoTests
{
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3];
    private static readonly byte[] Png = [0x89, .. "PNG\r\n"u8, 0x1A, .. "\n"u8, 1];
    private static readonly byte[] WebP = [.. "RIFF"u8, 1, 2, 3, 4, .. "WEBP"u8];

    private readonly Pet _pet = Pet.Create(
        new PetDetails("Peppy", Species.Dog, null, null, null), new DateOnly(2026, 6, 15));

    [Fact]
    public void Type_is_detected_from_the_content()
    {
        Assert.Equal("image/jpeg", _pet.ChangePhoto(Jpeg).ContentType);
        Assert.Equal("image/png", _pet.ChangePhoto(Png).ContentType);
        Assert.Equal("image/webp", _pet.ChangePhoto(WebP).ContentType);
    }

    [Fact]
    public void Pet_refers_to_its_latest_photo()
    {
        var first = _pet.ChangePhoto(Jpeg);
        var second = _pet.ChangePhoto(Jpeg);

        Assert.NotEqual(first.Id, second.Id);
        Assert.Equal(second.Id, _pet.PhotoId);

        _pet.RemovePhoto();
        Assert.Null(_pet.PhotoId);
    }

    [Fact]
    public void Other_files_are_rejected_and_the_old_photo_stays()
    {
        var photo = _pet.ChangePhoto(Jpeg);

        AssertInvalid([]);
        AssertInvalid("<svg onload=alert(1)>"u8.ToArray());

        Assert.Equal(photo.Id, _pet.PhotoId);
    }

    [Fact]
    public void Photo_has_a_maximum_size()
    {
        byte[] largest = [.. Jpeg, .. new byte[PetPhoto.MaxBytes - Jpeg.Length]];
        _pet.ChangePhoto(largest);

        AssertInvalid([.. largest, 0]);
    }

    private void AssertInvalid(byte[] content)
    {
        var exception = Assert.Throws<ValidationException>(() => _pet.ChangePhoto(content));
        Assert.Equal(["photo"], exception.Errors.Keys);
    }
}
