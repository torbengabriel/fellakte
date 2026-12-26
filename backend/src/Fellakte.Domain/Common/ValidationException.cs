namespace Fellakte.Domain.Common;

/// <summary>Thrown when an entity would violate its rules. Errors are grouped by field.</summary>
public sealed class ValidationException(IReadOnlyDictionary<string, string[]> errors)
    : Exception("One or more fields are invalid.")
{
    public IReadOnlyDictionary<string, string[]> Errors { get; } = errors;
}
