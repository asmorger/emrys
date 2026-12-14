using Bobcat;
using Bobcat.Xunit;
using Xunit;

namespace Specifications;

// The sample of the template bobcat: one specification of each result that emrys shows.
public class Counter
{
    public int Value;

    [Given("Start with {value}")]
    internal void StartWith(int value) => Value = value;

    [When("Add {amount}")]
    internal void Add(int amount) => Value += amount;

    [Then("The value is {expected}")]
    internal void ValueIs(int expected) => Assert.Equal(expected, Value);
}

[BobcatFeature("Advance a brief"), Trait("feature", "advance")]
public class AdvanceSpecs
{
    private readonly Counter _counter = new();

    [Fact(DisplayName = "1 and 2 make 3")]
    public void a_passing_specification()
    {
        _counter.StartWith(1);
        _counter.Add(2);
        _counter.ValueIs(3);
    }

    [Fact]
    public void a_failing_specification()
    {
        _counter.StartWith(1);
        _counter.ValueIs(5);
    }

    [Fact(Skip = "pending", DisplayName = "a pending specification")]
    public void a_pending_specification() { }

    [BobcatSpec(Lifecycle = Lifecycle.Acceptance)]
    public void an_acceptance_specification_that_fails()
    {
        _counter.StartWith(1);
        _counter.ValueIs(7);
    }
}

// A feature whose id starts with the id of the other: the adapter must not run it for "advance".
[BobcatFeature("Advance more"), Trait("feature", "advance-more")]
public class AdvanceMoreSpecs
{
    [Fact]
    public void another_feature_passes() => Assert.True(true);
}
