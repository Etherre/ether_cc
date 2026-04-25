int test_array() {
    int arr[5];
    arr[0] = 10;
    arr[1] = 20;
    return arr[0] + arr[1];
}

int test_logical() {
    int a = 1;
    int b = 0;
    if (a && b) {
        return 0;
    }
    if (a || b) {
        return 1;
    }
    return 0;
}

int main() {
    return test_array() + test_logical();
}
