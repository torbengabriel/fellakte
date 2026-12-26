using Fellakte.Domain.Common;

namespace Fellakte.Domain.Medications;

/// <summary>Records that a scheduled dose was given.</summary>
public sealed class MedicationIntake
{
    private MedicationIntake(Guid id, Guid medicationId, DateOnly date, TimeOnly? time, DateTimeOffset givenAt)
    {
        Id = id;
        MedicationId = medicationId;
        Date = date;
        Time = time;
        GivenAt = givenAt;
    }

    public Guid Id { get; }
    public Guid MedicationId { get; }

    /// <summary>The day the dose was scheduled for.</summary>
    public DateOnly Date { get; }

    /// <summary>The time the dose was scheduled for, or <c>null</c> if the plan has no times.</summary>
    public TimeOnly? Time { get; }

    /// <summary>When the dose was marked as given.</summary>
    public DateTimeOffset GivenAt { get; }

    /// <exception cref="ValidationException">The plan has no such dose, or it lies in the future.</exception>
    public static MedicationIntake Create(
        Medication medication, DateOnly date, TimeOnly? time, DateOnly today, DateTimeOffset now)
    {
        var errors = new ValidationErrors();

        if (date > today)
        {
            errors.Add("date", "Doses in the future cannot be marked as given.");
        }
        else if (!medication.IsDueOn(date))
        {
            errors.Add("date", "The medication is not due on this day.");
        }

        var timeIsScheduled = time is null ? medication.Times.Count == 0 : medication.Times.Contains(time.Value);
        if (!timeIsScheduled)
        {
            errors.Add("time", "Time must be one of the times in the medication plan.");
        }

        errors.ThrowIfAny();

        return new MedicationIntake(Guid.CreateVersion7(), medication.Id, date, time, now);
    }
}
