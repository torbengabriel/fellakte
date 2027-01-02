using Microsoft.AspNetCore.OpenApi;
using Microsoft.OpenApi;

namespace Fellakte.Api.Json;

/// <summary>Describes times as "HH:mm" in OpenAPI, which cannot see what <see cref="HourMinuteConverter"/> does.</summary>
public sealed class HourMinuteSchemaTransformer : IOpenApiSchemaTransformer
{
    private const string Pattern = "^([01][0-9]|2[0-3]):[0-5][0-9]$";

    public Task TransformAsync(
        OpenApiSchema schema, OpenApiSchemaTransformerContext context, CancellationToken cancellationToken)
    {
        var type = context.JsonTypeInfo.Type;

        if (type == typeof(TimeOnly))
        {
            schema.Type = JsonSchemaType.String;
            schema.Pattern = Pattern;
        }
        else if (type == typeof(TimeOnly?))
        {
            schema.Type = JsonSchemaType.String | JsonSchemaType.Null;
            schema.Pattern = Pattern;
        }
        else if (type.IsAssignableTo(typeof(IEnumerable<TimeOnly>)))
        {
            schema.Items = new OpenApiSchema { Type = JsonSchemaType.String, Pattern = Pattern };
        }

        return Task.CompletedTask;
    }
}
