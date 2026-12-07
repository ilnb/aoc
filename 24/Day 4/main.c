#include <assert.h>
#include <malloc.h>
#include <stdio.h>
#include <string.h>

constexpr int LEN = 140;

typedef char *data;

int main() {
  int xmas = 0;
  FILE *f = fopen("input", "r");
  assert(f && "input file missing");
  data *line = malloc(LEN * sizeof(data));
  for (int j = 0; j < LEN; j++) {
    char c;
    line[j] = malloc(LEN + 1);
    fscanf(f, "%s\n", line[j]);
  }
  fclose(f);
  // horizontal
  for (int i = 0; i < LEN; i++)
    for (int j = 0; j < LEN; j++)
      if (line[j][i] == 'X' || line[j][i] == 'S')
        if (!strncmp(line[j] + i, "XMAS", 4) || !strncmp(line[j] + i, "SAMX", 4))
          xmas++;
  // vertical
  for (int i = 0; i < LEN; i++)
    for (int j = 0; j < LEN - 3; j++)
      if (line[j][i] == 'X' || line[j][i] == 'S') {
        char s[5] = {0};
        for (int k = 0; k < 0 + 4; k++)
          s[k] = line[k + j][i];
        if (!strncmp(s, "SAMX", 4) || !strncmp(s, "XMAS", 4))
          xmas++;
      }
  // diagonal forward
  for (int i = 0; i < LEN - 3; i++)
    for (int j = 0; j < LEN - 3; j++)
      if (line[j][i] == 'X' || line[j][i] == 'S') {
        char s[5];
        for (int k = 0; k < 4; k++)
          s[k] = line[k + j][i + k];
        if (!strncmp(s, "SAMX", 4) || !strncmp(s, "XMAS", 4))
          xmas++;
      }
  // diagonal backward
  for (int i = 3; i < LEN; i++)
    for (int j = 0; j < LEN - 3; j++)
      if (line[j][i] == 'X' || line[j][i] == 'S') {
        char s[5] = {0};
        for (int k = 0; k < 0 + 4; k++)
          s[k] = line[k + j][i - k];
        if (!strncmp(s, "SAMX", 4) || !strncmp(s, "XMAS", 4))
          xmas++;
      }
  // mas
  int mas = 0;
  for (int i = 1; i < LEN - 1; i++)
    for (int j = 1; j < LEN - 1; j++)
      if (line[j][i] == 'A') {
        if ((line[j + 1][i - 1] == 'M' && line[j - 1][i - 1] == 'M' && line[j + 1][i + 1] == 'S' && line[j - 1][i + 1] == 'S'))
          mas++;
        else if ((line[j + 1][i - 1] == 'S' && line[j - 1][i - 1] == 'S' && line[j + 1][i + 1] == 'M' && line[j - 1][i + 1] == 'M'))
          mas++;
        else if ((line[j + 1][i - 1] == 'M' && line[j + 1][i + 1] == 'M' && line[j - 1][i - 1] == 'S' && line[j - 1][i + 1] == 'S'))
          mas++;
        else if ((line[j + 1][i - 1] == 'S' && line[j + 1][i + 1] == 'S' && line[j - 1][i - 1] == 'M' && line[j - 1][i + 1] == 'M'))
          mas++;
      }
  printf("xmas: %d\nmas: %d\n", xmas, mas);
  for (int i = 0; i < LEN; i++)
    free(line[i]);
  free(line);
  return 0;
}
