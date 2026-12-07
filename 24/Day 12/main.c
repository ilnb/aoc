#include "list.h"
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

typedef uint64_t u64;

typedef struct {
  int x, y;
  list_head node;
} qnode;

#define insert(head, nx, ny)                                                                                                                                                       \
  {                                                                                                                                                                                \
    ptr = malloc(sizeof *ptr);                                                                                                                                                     \
    *ptr = (qnode){nx, ny, (list_head){}};                                                                                                                                         \
    list_add_head(&ptr->node, &head);                                                                                                                                              \
  }

constexpr int N = 140;

#define valid(x, y) (x >= 0 && x < N && y >= 0 && y < N)

int dirs[5] = {1, 0, -1, 0, 1};

u64 bfs(int i, int j, char (*grid)[N + 1], bool (*vis)[N]) {
  u64 ar = 0, peri = 0;
  list_head curr = LIST_HEAD_INIT(curr);
  qnode *ptr;
  insert(curr, i, j);
  vis[i][j] = true;
  while (!list_empty(&curr)) {
    ptr = list_entry(curr.next, qnode, node);
    auto e = *ptr;
    list_del(&ptr->node);
    free(ptr);
    int x = e.x, y = e.y;
    int edge = 4;
    for (int k = 0; k < 4; k++) {
      int nx = x + dirs[k], ny = y + dirs[k + 1];
      if (!valid(nx, ny) || grid[nx][ny] != grid[x][y])
        continue;
      edge--;
      if (!vis[nx][ny]) {
        vis[nx][ny] = true;
        insert(curr, nx, ny);
      }
    }
    ar++;
    peri += edge;
  }
  return peri * ar;
}

int main() {
  FILE *f = fopen("input", "r");
  assert(f && "input file missing");

  char grid[N][N + 1];
  for (int i = 0; i < N; i++)
    fscanf(f, "%s\n", grid[i]);
  fclose(f);

  bool vis[N][N] = {};
  u64 p1 = 0;
  for (int i = 0; i < N; i++)
    for (int j = 0; j < N; j++)
      if (!vis[i][j])
        p1 += bfs(i, j, grid, vis);
  printf("%lu\n", p1);

  return 0;
}
