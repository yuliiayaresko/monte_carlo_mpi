#include <iostream>
#include <random>
#include <cstdlib>
#include <mpi.h>

int main(int argc, char* argv[]) {
    MPI_Init(&argc, &argv);

    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);

    long long N = (argc > 1) ? atoll(argv[1]) : 1000000;

    long long base = N / size;
    long long rem = N % size;
    long long local_N = base + (rank < rem ? 1 : 0);
    long long start = rank * base + (rank < rem ? rank : rem);
    long long end = start + local_N;

    long long local_inside = 0;
    std::mt19937_64 rng(42 + rank);
    std::uniform_real_distribution<double> dist(0.0, 1.0);

    MPI_Barrier(MPI_COMM_WORLD);
    double t_start = MPI_Wtime();

    for (long long i = start; i < end; i++) {   
        double x = dist(rng);
        double y = dist(rng);
        if (x * x + y * y <= 1.0) local_inside++;
    }

    long long total_inside = 0;
    MPI_Reduce(&local_inside, &total_inside, 1, MPI_LONG_LONG, MPI_SUM, 0, MPI_COMM_WORLD);

    double local_time = MPI_Wtime() - t_start;
    double max_time = 0;
    MPI_Reduce(&local_time, &max_time, 1, MPI_DOUBLE, MPI_MAX, 0, MPI_COMM_WORLD);

    if (rank == 0) {
        std::cout << "Processes: " << size << std::endl;
        std::cout << "N = " << N
            << " (rank 0: " << (base + (0 < rem ? 1 : 0)) << " points, "
            << "rank " << size - 1 << ": "
            << (base + (size - 1 < rem ? 1 : 0)) << " points)" << std::endl;
        std::cout << "Pi = " << 4.0 * total_inside / N << std::endl;
        std::cout << "Time: " << max_time << " sec" << std::endl;
    }

    MPI_Finalize();
    return 0;
}