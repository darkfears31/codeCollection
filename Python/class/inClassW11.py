import numpy as np
N=5
#arr = np.array([1,2,3,4,5,6,7,8,9,10,11,12]).reshape((2,3,2))
#print(arr.shape)
#print(arr.ndim)
#print(arr.size)
#print(arr.dtype)
#
#arr1=np.array([1,2,3,4], dtype=int)
#arr2=np.array([1,2,3,4], dtype=np.int8)
#arr3=np.array([1,2,3,4], dtype='int8')
#print(arr1.dtype,arr2.dtype,arr3.dtype)
#arr1=arr1.astype(np.int8)
#print(arr1.dtype,arr2.dtype,arr3.dtype)

#ar1=np.random.randint(1,9,size=(N,N))
#ar2=np.random.randint(1,9,size=(N,N))
#print(ar1)
#print(ar2)
#
#c=np.empty((N,N))
#for i in range(N):
#    for j in range(N):
#        c[i][j]=ar1[i][j]+ar2[i][j]
#print(c)
#
#ar=ar1+ar2
#print(ar)

#ar1=np.linspace(1,10,51)
#print(ar1[:10])

#ar=np.random.uniform(1,5, size=(2,2,2)).astype(np.float32)
#lk=np.empty_like(ar)
#print(ar.shape,'\t\t', lk.shape)
#print(ar.dtype,'\t\t', lk.dtype)
#print(ar.ndim,'\t\t', lk.ndim)


#ar0=np.arange(12)
#print(ar0)
#ar1=ar0.reshape((2,6))
#print(ar1)
#ar2=ar0.reshape((3,4))
#print(ar2)
#ar3=ar0.reshape((3,2,2))
#print(ar3)
#
#ar0[5]=50
#ar1=ar0.reshape((2,6))
#print(ar1)
#ar2=ar0.reshape((3,4))
#print(ar2)
#ar3=ar0.reshape((3,2,2))
#print(ar3)



#N=10
#ar=np.random.randint(1,5,size=(N,N)).astype(np.uint8)
##np.save('data.npy',ar)
#
#load_dt=np.load('data.npy')
#print(load_dt)


N=25
A=np.round(np.random.uniform(-100,500,size=(N,N)),2)
b=np.round(np.random.uniform(-100,500,size=(N,1)),2).T
det_A=np.linalg.det(A)
if det_A==0:
    print('The equation system does not have solution.')
else:
    res=[]
    for i in range(N):
        tm=A.copy()
        tm[:,i]=b
        det=np.linalg.det(tm)
        x=det/det_A
        res.append(x)
for i in range(N):
    print(f"x[{i}]={res[i]}")
