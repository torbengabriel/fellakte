namespace Fellakte.Domain.Common;

/// <summary>Collects the errors of all fields, so that they can be reported at once.</summary>
internal sealed class ValidationErrors
{
    private readonly Dictionary<string, string[]> _errors = [];

    public void Add(string field, string message) => _errors[field] = [message];

    public void AddIfTooLong(string field, string label, string? value, int maxLength)
    {
        if (value?.Length > maxLength)
        {
            Add(field, $"{label} must not exceed {maxLength} characters.");
        }
    }

    public void ThrowIfAny()
    {
        if (_errors.Count > 0)
        {
            throw new ValidationException(_errors);
        }
    }
}
