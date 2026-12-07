#include <assert.h>
#include <stdio.h>
#include <stdlib.h>

constexpr int RULES = 1176;
constexpr int UPDATES = 194;

typedef struct {
  int main;
  int sub;
} rule;

bool check_update(rule *, int *, int);
void fixer(rule *, int *, int);

#define swap(a, b)                                                                                                                                                                 \
  do {                                                                                                                                                                             \
    static_assert(_Generic((a), typeof_unqual((b)): 1, default: 0), "swap needs arguments of the same type.");                                                                     \
    auto _swap_tmp = a;                                                                                                                                                            \
    a = b;                                                                                                                                                                         \
    b = _swap_tmp;                                                                                                                                                                 \
  } while (0)

int main() {
  rule *rules = malloc(RULES * sizeof(rule));
  FILE *f = fopen("input", "r");
  assert(f && "input file missing");
  int ordered = 0, rest = 0;
  // rule parsing
  for (int i = 0; i < RULES; i++)
    fscanf(f, "%d|%d\n", &rules[i].main, &rules[i].sub);
  // update parsing
  for (int i = 0; i < UPDATES; i++) {
    int count = 0, offset = 0;
    char c;
    while ((c = fgetc(f)) != '\n') {
      if (c == ',')
        count++;
      offset++;
    }
    count++, offset++;
    int *updates = malloc(sizeof(int) * count);
    fseek(f, -offset, SEEK_CUR);
    for (int j = 0; j < count - 1; j++)
      fscanf(f, "%d,", &updates[j]);
    fscanf(f, "%d\n", &updates[count - 1]);
    int *kek = nullptr, p = 0;
    // valid updates
    bool flag = check_update(rules, updates, count);
    if (flag)
      ordered += updates[count / 2];
    else {
      p = count;
      kek = malloc(sizeof(int) * p);
      for (int j = 0; j < p; j++)
        kek[j] = updates[j];
    }
    // invalid ones
    if (p > 0) {
      fixer(rules, kek, p);
      rest += kek[p / 2];
    }
    free(kek);
    free(updates);
  }
  free(rules);
  fclose(f);
  printf("ordered: %d\nrest: %d\n", ordered, rest);
  return 0;
}

bool check_update(rule *rules, int *updates, int count) {
  bool flag = true;
  for (int j = 0; flag && j < count; j++)
    for (int k = 0; k < count; k++) {
      int m = updates[j];
      int n = updates[k];
      for (int l = 0; flag && l < RULES; l++)
        if (k > j && m == rules[l].sub && n == rules[l].main || k < j && m == rules[l].main && n == rules[l].sub)
          flag = false;
    }
  return flag;
}

void fixer(rule *rules, int *kek, int count) {
  for (int j = 0; j < count; j++)
    for (int k = 0; k < count; k++)
      for (int l = 0; l < RULES; l++)
        if (k > j && kek[j] == rules[l].sub && kek[k] == rules[l].main && k < j && kek[j] == rules[l].main && kek[k] == rules[l].sub)
          swap(kek[j], kek[k]);
}
