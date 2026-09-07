# ===----------------------------------------------------------------------=== #
# Copyright (c) 2026, Modular Inc. All rights reserved.
#
# Licensed under the Apache License v2.0 with LLVM Exceptions:
# https://llvm.org/LICENSE.txt
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
# ===----------------------------------------------------------------------=== #

# Regression for https://github.com/modular/modular/issues/6935:
# UInt64(UInt32(Int32(-1))) must zero-extend, not sign-extend. The composed
# form used to fold into a single sext.

# RUN: %mojo %s | FileCheck %s

def to_u32(v: Int32) -> UInt32:
    return UInt32(v)


def to_i32(v: UInt32) -> Int32:
    return Int32(v)


def main():
    var v = Int32(-1)

    var step = UInt32(v)
    # CHECK: 4294967295
    print(UInt64(step))
    # CHECK: 4294967295
    print(UInt64(UInt32(v)))

    var a = to_u32(v)
    # CHECK: 4294967295
    print(UInt64(a))
    # CHECK: 4294967295
    print(UInt64(to_u32(v)))

    # Dual of the above (https://github.com/modular/modular/issues/5279):
    # UInt32 -> Int32 -> Int64 must sign-extend.
    var u = UInt32(0xFFFFFFFF)
    var step_s = Int32(u)
    # CHECK: -1
    print(Int64(step_s))
    # CHECK: -1
    print(Int64(Int32(u)))
    # CHECK: -1
    print(Int64(to_i32(u)))
