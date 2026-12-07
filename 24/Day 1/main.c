#include <assert.h>
#include <stdio.h>
#include <stdlib.h>

constexpr int LEN = 1000;

void sel_sort(int *arr, int n) {
  for (int i = 0; i < n - 1; i++) {
    int min = i;
    for (int j = i + 1; j < n; j++)
      if (arr[j] < arr[min])
        min = j;
    int t = arr[min];
    arr[min] = arr[i];
    arr[i] = t;
  }
}

int main() {
  FILE *f = fopen("input", "r");
  assert(f && "input file missing");
  int *num1 = malloc(sizeof(int) * LEN);
  int *num2 = malloc(sizeof(int) * LEN);
  for (int i = 0; i < LEN; i++)
    fscanf(f, "%d   %d\n", num1 + i, num2 + i);
  fclose(f);
  sel_sort(num1, LEN);
  sel_sort(num2, LEN);
  int dis = 0;
  for (int i = 0; i < LEN; i++) {
    int n = num1[i] - num2[i];
    dis += abs(n);
  }
  int sim = 0;
  for (int i = 0; i < LEN; i++) {
    int count = 0;
    for (int j = 0; j < LEN; j++)
      if (num1[i] == num2[j])
        count++;
    sim += num1[i] * count;
  }
  printf("Distance: %d\nSimilarity score: %d\n", dis, sim);
  free(num1);
  free(num2);
  return 0;
}
