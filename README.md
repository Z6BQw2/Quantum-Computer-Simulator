# Quantum-Computer-Simulator
The Goal of the project is to implement a simulator of a Quantum Computer first in raw Python (To get an idea of the necessary parts), and then in x86 32b ASM without FPU (I wanted to code something that would run on very old computers (< 1970), as a nod to Luminet's achievement).

The Python version is complete, but it uses a suboptimal algorithm to apply the gates.
The ASM version is almost complete, and unlike the Python version, it uses a more optimized algorithm to apply gates (albeit with dirty memory management slowing the code down). The only missing part is a function to apply a CNOT gate. The reason for this choice is explained within quantum_system.asm, but it can be summed up as: I already coded a functional function that implements a same logic, so I do not see anything I could learn from taking hours to reimplement a slightly different version of my code. I would rather allocate this time to another project of mine.

Afterall, the main goal of this project was to learn Quantum-based algorithms, in order to help my main project, which relies on TNs, of which the math is close to that of Quantum Systems.
