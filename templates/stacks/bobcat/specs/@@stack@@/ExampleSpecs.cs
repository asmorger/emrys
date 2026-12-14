using Xunit;

namespace Specifications;

// An example of a pending specification of the stack @@stack@@, from the template bobcat of emrys.
// It carries the feature id "example". Give it the id of a feature of docs/feature-map.yml, or
// delete this file when the stack has its first specification.
[Trait("feature", "example")]
public class ExampleSpecs
{
    [Fact(Skip = "pending", DisplayName = "An example: the Product Owner reads this sentence before the code exists")]
    public void an_example() { }
}
