import numpy as np
from math import sqrt
from typing import TypeVar, List, Generic

T = TypeVar('T')
CONST_ESPILON = 1e-5

# Je ne peux pas utiliser les complexes préimplantés, car la version Python ne sert que de 'plan' pour l'implémentation ASM
class complex():
    def __init__(self, re, im):
        self.re = re
        self.im = im

    def prod_c_in(self, p : complex):
        temp = self.re * p.im + p.re * self.im
        self.re = self.re * p.re - self.im * p.im
        self.im = temp

    def prod_c_ext(self, p : complex):
        return complex(self.re * p.re - self.im * p.im, self.re * p.im + p.re * self.im)

    def add_in(self, p : complex):
        self.re += p.re
        self.im += p.im

    def add_ext(self, p : complex):
        return complex(self.re + p.re, self.im + p.im)

    def prod_in(self, p):
        self.re *= p
        self.im *= p

    def prod_ext(self, p):
        return complex(self.re * p, self.im * p)

    def L1(self):
        return abs(self.re) + abs(self.im)
    
    def c_abs_sq(self):
        return abs(self.re)**2 + abs(self.im)**2
    
    def set_re(self, val):
        self.re = val

    def set_im(self, val):
        self.im = val

    def print_c(self):
        print("Re: ", self.re, " Im: ", self.im)

# La classe était utile conceptuellement, mais elle ne se généralise pas à un système de Qbits (du fait de l'intrication)...
"""
class qbit(complex, Generic[T]):
    def __init__(self, zero : complex, un : complex):
        if abs(complex.c_abs_sq(zero) + complex.c_abs_sq(un) - 1) >= CONST_ESPILON:
            raise Exception("Probabilité impossible")
        self.zero = zero
        self.un = un

    def is_valid(self):
        return abs(self.zero.c_abs_sq() + self.un.c_abs_sq() - 1) <= CONST_ESPILON
    
    def proba(self, val_to_check):
        if val_to_check == 0:
            return self.zero.c_abs_sq()
        elif val_to_check == 1:
            return self.un.c_abs_sq()
        
    def print_q(self):
        print("------------------------")
        print("|0>:")
        self.zero.print_c()
        print("|1>:")
        self.un.print_c()
        print("------------------------")     

def kronecker_2qbit(p : qbit[T], q : qbit[T]) -> List[qbit[T]]:
    return [
        complex(p.zero * q.zero, p.zero * q.un), 
        complex(p.un * q.zero, p.un * q.un)
        ]

# Oui, numpy le fait déjà, mais le but est de m'assurer que je comprend chaque morceau
# Je crois que cette fonction constitue un crime contre l'humanité: O(n²m²) xD
def kronecker_general(A: List[List[T]], B: List[List[T]]):
    m, n = len(A), len(A[0])
    p, q = len(B), len(B[0])

    res = [[0 for _ in range(n * q)] for _ in range(m * p)]

    for i in range(m):
        for j in range(n):
            for k in range(p):
                for l in range(q):
                    res[i*p + k][j*q + l] = A[i][j] * B[k][l]
    return res

def apply_gate(gate : List[T][T], p : List[qbit[T]]) -> List[qbit[T]]:
    res = []
    for i in range(len(gate_H)):
        temp = complex(0, 0)
        for j in range(len(p)):
            temp.add_in(p[j].zero.prod_ext(gate[i][2*j]))
            temp.add_in(p[j].un.prod_ext(gate[i][2*j+1]))
        if i%2==1:
            res.append(qbit(mem, temp))
        mem = temp
    return res  

def print_n_qbit(l_qbit : List[qbit[T]]):
    for i in range((len(l_qbit) + 1) // 2):
        print("q_bit ", i)
        l_qbit[2*i].print_q()
        print()
"""

class QuantumSystem(Generic[T]):
    def __init__(self, num_qbit):
        self.num_qbit = num_qbit
        self.state_vector_size = 2**num_qbit
        self.state_vector = [complex(0, 0) for _ in range(self.state_vector_size)]
        self.state_vector[0] = complex(1, 0)

    def is_valid(self):
        sum = 0
        for val in self.state_vector:
            sum += complex.c_abs_sq(val)
        return abs(sum - 1) <= CONST_ESPILON

    def distribution(self):
        show = 0
        print("Proba: ")
        for i in range(self.state_vector_size):
            show = bin(i)[2::]
            print("|", show, "> : ", complex.c_abs_sq(self.state_vector[i]))

    def expand(self, q):
        res = []

        m, n = self.state_vector_size, q.state_vector_size

        for i in range(m):
            for j in range(n):
                res.append(self.state_vector[i].prod_c_ext(q.state_vector[j]))
        
        self.state_vector = res
        self.state_vector_size = len(res)
        self.num_qbit += q.num_qbit

    # 'pos' contient de premier qbit receveur
    def apply_gate(self, pos : int, gate):
        res = [complex(0, 0) for _ in range(self.state_vector_size)]

        n = len(gate)
        available_qbits = self.num_qbit - pos
        
        if((n & (n-1)) != 0 or which_power_of_two(n) > available_qbits):
            raise Exception("Gate can't be applied.")
        
        I1 = identity(2**pos) # La version Python reforme la porte complète par soucis de simplicité. La version ASM n'appliquera la porte qu'aux qbits concernés.
        I2 = identity(2**(self.num_qbit - (pos + which_power_of_two(n))))

        partial_gate = kronecker_general(gate, I2)
        general_gate = kronecker_general(I1, partial_gate)

        for i in range(len(general_gate[0])):
            for j in range(self.state_vector_size):
                res[i].add_in(self.state_vector[j].prod_c_ext(general_gate[i][j]))

        self.state_vector = res

        
def identity(n):
    return [[complex(1, 0) if i == j else complex(0, 0) for i in range(n)] for j in range(n)]

# Une recherche binaire serait meilleure dans le cadre général. A modifier si je me sens de le faire, mais bon, à quelques cycles près, ce serait juste pour flex.
def which_power_of_two(n):
    count = 0

    while(n != 1):
        n = n >> 1
        count += 1

    return count

def kronecker_general(A: List[List[T]], B: List[List[T]]):
    m, n = len(A), len(A[0])
    p, q = len(B), len(B[0])

    res = [[0 for _ in range(n * q)] for _ in range(m * p)]

    for i in range(m):
        for j in range(n):
            for k in range(p):
                for l in range(q):
                    res[i*p + k][j*q + l] = A[i][j].prod_c_ext(B[k][l])
    return res

"""
complex_1_0 = complex(1, 0)
complex_1_1 = complex(0, 0)
test_1 = QuantumSystem(1)
print(test_1.is_valid())
test_1.distribution()

test_2 = QuantumSystem(1)
test_2.expand(test_1)
print(test_2.is_valid())
test_2.distribution()
"""

"""
print(qbit.proba(test_1, 0))
print(qbit.proba(test_1, 1))

complex_2_0 = complex(1/sqrt(2), 0)
complex_2_1 = complex(0, 1/sqrt(2))

test_2 = qbit(complex_2_0, complex_2_1)

test_2.print_q()

gate_H = [[1/sqrt(2), 1/sqrt(2)], [1/sqrt(2), -1/sqrt(2)]]
test_3 = apply_gate(gate_H, [test_2])

print_n_qbit(test_3)
test_3[0].print_q()
print(test_3[0].proba(0))

print(kronecker_general([[1, 2], [3, 4]], [[10, 20], [30, 40]]))
"""

# Deutsch
zero = complex(0,0)
un = complex(1,0)
moins_un = complex(-1, 0)
Q = QuantumSystem(2)
Q.apply_gate(1, [[zero, un],[un, zero]])
H_gate = [[un.prod_ext(2**(-1/2)), un.prod_ext(2**(-1/2))],[un.prod_ext(2**(-1/2)), moins_un.prod_ext(2**(-1/2))]]
Q.apply_gate(0, H_gate)
Q.apply_gate(1, H_gate)
CNOT = [[un, zero, zero, zero], [zero, un, zero, zero], [zero, zero, zero, un], [zero, zero, un, zero]]
Q.apply_gate(0, CNOT)
Q.apply_gate(0, H_gate)
Q.apply_gate(1, H_gate)
Q.distribution()