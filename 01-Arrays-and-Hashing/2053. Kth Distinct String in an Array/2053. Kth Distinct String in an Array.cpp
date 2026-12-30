1class Solution {
2public:
3    string kthDistinct(vector<string>& arr, int k) {
4        unordered_map<string, int> freq;
5        for (const string& s : arr) {
6            freq[s]++;
7        }
8        for (const string& s : arr) {
9            if (freq[s] == 1) {
10                k--;
11                if (k == 0) return s;
12            }
13        }
14        return ;
15    }
16};