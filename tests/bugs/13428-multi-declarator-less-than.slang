// Regression test for a local declaration with several declarators where an
// initializer references an earlier declarator of the same statement directly
// before `<`. The parser decides whether `<` starts generic arguments by
// checking the term with the semantic visitor, so the earlier declarator must
// already be in scope, as in C and HLSL: a declarator's name is in scope from
// the end of its own declarator.

//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type

//TEST_INPUT:ubuffer(data=[5 0 0 0 0 0 0 0 0 0], stride=4):out,name=outputBuffer
RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain(uint3 dispatchThreadID : SV_DispatchThreadID)
{
    // The report's failing form: the earlier declarator's name, directly
    // before `<`, in a later initializer of the same declaration statement.
    int j = outputBuffer[0], k = j < 2;

    // Also when the reference sits inside a larger expression, and on a
    // declarator whose shared modifiers are attached only after the
    // statement finishes parsing.
    int a = outputBuffer[0], b = a + (a < 2);
    const int c0 = 5, c1 = c0 < 2;

    // A multi-declarator for-statement initializer parses through the
    // same loop.
    int forSum = 0;
    for (int i = 0, n = i < 3; i < n + 5; i++)
        forSum += i;

    // Previously working forms must keep compiling.
    int c = j, d = (c) < 2;
    int e = j > 2;
    int f = j <= 2;
    int g = j << 1;
    int h = j;

    outputBuffer[0] = k; // CHECK: 0
    outputBuffer[1] = b; // CHECK: 5
    outputBuffer[2] = d; // CHECK: 0
    outputBuffer[3] = e; // CHECK: 1
    outputBuffer[4] = f; // CHECK: 0
    outputBuffer[5] = g; // CHECK: 10
    outputBuffer[6] = h; // CHECK: 5
    outputBuffer[7] = c1; // CHECK: 0
    outputBuffer[8] = forSum; // CHECK: 15
    outputBuffer[9] = k + e; // CHECK: 1
}
