using Fellakte.Domain.Common;
using Microsoft.AspNetCore.Http.HttpResults;

namespace Fellakte.Api.Pictures;

/// <summary>Receives and sends pictures as they are, without JSON.</summary>
internal static class PictureTransfer
{
    /// <summary>Stops as soon as the picture is known to be too large. The domain then rejects it.</summary>
    public static async Task<byte[]> ReadPictureAsync(this Stream body, CancellationToken cancellationToken)
    {
        using var content = new MemoryStream();
        var buffer = new byte[64 * 1024];
        int count;

        while (content.Length <= Picture.MaxBytes && (count = await body.ReadAsync(buffer, cancellationToken)) > 0)
        {
            content.Write(buffer, 0, count);
        }

        return content.ToArray();
    }

    /// <summary>A new picture gets a new address, so browsers can keep this one for good.</summary>
    public static FileContentHttpResult SendPicture(this HttpResponse response, byte[] content, string contentType)
    {
        response.Headers.CacheControl = "private, max-age=31536000, immutable";
        response.Headers.XContentTypeOptions = "nosniff";
        return TypedResults.File(content, contentType);
    }
}
