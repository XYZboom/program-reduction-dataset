define <2 x i8> @f(<2 x i8> %x) {
  %dec = add <2 x i8> %x, splat (i8 -1)
  %ult = icmp ult <2 x i8> %dec, splat (i8 -2)
  %not = xor <2 x i8> %x, <i8 poison, i8 -1>
  %ctlz = call <2 x i8> @llvm.ctlz.v2i8(<2 x i8> %not, i1 false)
  %sub = sub <2 x i8> splat (i8 8), %ctlz
  %shl = shl <2 x i8> splat (i8 1), %sub
  %r = select <2 x i1> %ult, <2 x i8> %shl, <2 x i8> splat (i8 1)
  ret <2 x i8> %r
}

declare <2 x i8> @llvm.ctlz.v2i8(<2 x i8>, i1 immarg)