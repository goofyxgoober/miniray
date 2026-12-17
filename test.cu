
 


#include <algorithm>
#include <cstddef>
#include <cstdlib>
#include <iostream>

__global__ void vecAdd(float* A, float* B, float* C, int vectorLength){

    int i = blockDim.x*blockIdx.x + threadIdx.x;
    if(i < vectorLength){
        C[i] = A[i]+ B[i];
    } 

}

void initArray(float* A, int vectorLength, bool zeros){
    for(size_t i{};i<vectorLength;i++){
        A[i]=0;
        if(!zeros){
            A[i]=i;
        }
    }
}

bool checkArray(float* C, int vectorLength){
    for(size_t i{}; i<vectorLength;i++){
        if(i*2!=C[i])
            return false;
    }
    return true;
}


int main(){


    float *host_a = nullptr, *host_b = nullptr, *host_c=nullptr;
    float *dev_a=nullptr, *dev_b=nullptr, *dev_c=nullptr;


    int vectorLength = 1024;
    size_t bytes = sizeof(float)*vectorLength;
    




    cudaMalloc(&dev_a,bytes);
    cudaMalloc(&dev_b,bytes);
    cudaMalloc(&dev_c,bytes);
    cudaMallocHost(&host_a, bytes);
    cudaMallocHost(&host_b, bytes);
    cudaMallocHost(&host_c, bytes);

    initArray(host_a, vectorLength,false);
    initArray(host_b, vectorLength,false);
    initArray(host_c, vectorLength,true);

    cudaMemcpy(dev_a, host_a, bytes, cudaMemcpyHostToDevice);
    cudaMemcpy(dev_b, host_b, bytes, cudaMemcpyHostToDevice);
    
    int threads = 256; 
    int blocks = (vectorLength+threads - 1)/threads;
    vecAdd<<<blocks,threads>>>(dev_a,dev_b,dev_c,vectorLength);

    cudaMemcpy(host_c,dev_c,bytes,cudaMemcpyHostToDevice);
    std::cout<<"Array Check: "<<checkArray(host_c, vectorLength)<<std::endl;


    cudaFree(dev_a);
    cudaFree(dev_b);
    cudaFree(dev_c);
    cudaFreeHost(host_a);
    cudaFreeHost(host_b);
    cudaFreeHost(host_c);
}