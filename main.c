#include <stdio.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>
#include <unistd.h>
#include <errno.h>
#include <stdlib.h>
#include <string.h>

#define MAX_BUFFER 1024
#define PROCFS_FILE_ARG1 "/proc/a1poba"
#define PROCFS_FILE_ARG2 "/proc/a2poba"
#define PROCFS_FILE_RES "/proc/repoba"
#define PROCFS_FILE_CTRL "/proc/ctpoba"
#define PROCFS_FILE_STATE "/proc/stpoba"

char* read_from_file(char *);

int write_to_file(char *, char *);

char* calculate_prod(const char *, const char *);

int test_module();

double mantissa_to_decimal(char *);

void convert(char *);

void hex_to_bin_64(const char *, char *);

int main(void){
	int test = test_module();
	if(test > 0){
		printf("TEST FAILED at %d values\n",test);
	}
	else{
		printf("====== TEST PASSED =====\n");
	}
	return 0;
}

// zamienia mantysę na double
double mantissa_to_decimal(char* m) {
    double weight = 0.5;
    double val = 1;
    while (*m) {
        if (*m == '1')
            val += weight;
        
        weight *= 0.5;
        m++;
    }
    return val;
}


// zamienia z postaci binarnej na notację naukową dziesiętną
void convert(char* n) {
    // odczytaj mantysę, wykładnik i znak
    // mantysa
    char mantissa[39]; // +1 dla tzw. null character 
    int i = 0;
    for (; i < 38; i++)
        mantissa[i] = n[i];
    
    mantissa[i] = '\0';
    // znak
    char sign = n[i];
     
    i++;
    // wykładnik
    // w tym momencie i = 39
    char exp[26];
    for (; i < 64; i++)
        exp[i - 39] = n[i];
    
    exp[i - 39] = '\0';
   // konwertuj te wartości na system dziesiętny
    double m = mantissa_to_decimal(mantissa);
    long e = strtol(exp, NULL, 2) - 1023;
    // liczba subnormalna
    if (e == -1023 && strspn(mantissa, "0") != 38) {
        m = m - 1;
        if (sign == '1')
            printf("-%f x 2^%ld", m, e+1);
        else
            printf("%f x 2^%ld", m, e+1);
    }
    // inf and NaN
    else if (strspn(exp, "1") == 25) {
        // inf
        if (strspn(mantissa, "0") == 38) {
            if (sign == '1')
                printf("-inf");
            else
                printf("inf");
        }
        // NaN
        else
            printf("NaN");
    }
    
    // 0
    else if (strspn(exp, "0") == 25 && strspn(mantissa, "0") == 38)
        printf("0");
    
    // negative
    else if (sign == '1')
        printf("-%f x 2^%ld", m, e);
    
    // positive
    else
        printf("%f x 2^%ld", m, e);
}



char* read_from_file(char *filePath){
    char* buffer = malloc(sizeof(char) * MAX_BUFFER);
	int file=open(filePath, O_RDONLY);
	if(file<0){
		 printf("Open %s - error number %d\n", filePath, errno);
		 exit(5);  // fatal error SIGTERM
	}
	int n = read(file, buffer, MAX_BUFFER);
	close(file);
	return buffer;
	 
}

int write_to_file(char *filePath, char *input){
	FILE *file=fopen(filePath, "w");
	if(file == NULL){
		 printf("Open %s - error number %d\n", filePath, errno);
		 exit(5);
	}
	fwrite(input, strlen(input), 1, file);
	fclose(file);
	return 0;
}

char* calculate_prod(const char* arg1, const char* arg2){
	write_to_file(PROCFS_FILE_ARG1, arg1);
	write_to_file(PROCFS_FILE_ARG2, arg2);

	write_to_file(PROCFS_FILE_CTRL, "0");
	write_to_file(PROCFS_FILE_CTRL, "1");
	char* read;
	do{
		read = read_from_file(PROCFS_FILE_STATE);
	 }
	while(!strcmp(read, "check result in repoba\n"));
	
    read = read_from_file(PROCFS_FILE_RES);
	printf("Arg1=%s, Arg2=%s, RES=%s\n", arg1, arg2, read);
	return read;
}

void hex_to_bin_64(const char *hex_str, char *bin_out) {
    unsigned long long num = strtoull(hex_str, NULL, 16);
    
    for (int i = 0; i < 64; i++) {
        bin_out[i] = ((num >> (63 - i)) & 1) ? '1' : '0';
    }
    bin_out[64] = '\0';
}

int test_module(){
    const char* args1[15] = {
        "0x80000000000003FF", // Test 1
        "0x80000000020003FF", // Test 2
        "0x80000000020003FF", // Test 3
        "0x8000000000000000", // Test 4
        "0x8000000000000000", // Test 5
        "0xC00000000000026E", // Test 6
        "0xC0000000000001A7", // Test 7
        // "0x8000000001FFFC00", // Test 8
        "0x80000000000003FF", // Test 9
        "0x80000000000003FF", // Test 10
        "0x80000000020003FF", // Test 11
        "0x0000000000000000", // Test 12
        "0x0000000003FFFFFF", // Test 13
        "0xFFFFFFFFFFFFFFFF", // Test 14
        "0x0000000001FFFFFF", // Test 15
        "0x0000000000000000"  // Test 16
    };

    const char* args2[15] = {
        "0x80000000000003FF", // Test 1
        "0x80000000000003FF", // Test 2
        "0x80000000020003FF", // Test 3
        "0x80000000000003FF", // Test 4
        "0x8000000000000409", // Test 5
        "0xC000000002000190", // Test 6
        "0xC000000002000190", // Test 7
        // "0xC000000005FFFC00", // Test 8
        "0x0000000000000000", // Test 9
        "0x0000000001FFFFFF", // Test 10
        "0x0000000001FFFFFF", // Test 11
        "0x0000000001FFFFFF", // Test 12
        "0x0000000001FFFFFF", // Test 13
        "0x80000000000003FF", // Test 14
        "0x00000000FFFFFFFF", // Test 15
        "0x00000000FFFFFFFF"  // Test 16
    };

    const char* results[15] = {
        "0x2000000000000400", // Test 1
        "0x2000000002000400", // Test 2
        "0x2000000000000400", // Test 3
        "0xC000000000000000", // Test 4
        "0x800000000000000A", // Test 5
        "0xC400000002000000", // Test 6
        "0x0000000000000000", // Test 7
        // "0x0000000001FFFFFF", // Test 8 (inf)
        "0x0000000000000000", // Test 9
        "0x0000000001FFFFFF", // Test 10 (+inf)
        "0x0000000003FFFFFF", // Test 11 (-inf)
        "0xFFFFFFFFFFFFFFFF", // Test 12 (NaN)
        "0x0000000003FFFFFF", // Test 13 (-inf)
        "0xFFFFFFFFFFFFFFFF", // Test 14 (NaN)
        "0xFFFFFFFFFFFFFFFF", // Test 15 (NaN)
        "0xFFFFFFFFFFFFFFFF"  // Test 16 (NaN)
    };

    char bin_buffer[65];

	for(int i=0; i<15; i++){
	    char* actual_res = calculate_prod(args1[i], args2[i]);
        
       
        printf("Zapis dziesiętny testu %d: \n", i+1);
        
        // arg1
        hex_to_bin_64(args1[i], bin_buffer);
        convert(bin_buffer);
        printf(" * ");
        
        // arg2
        hex_to_bin_64(args2[i], bin_buffer);
        convert(bin_buffer);
        
        printf(" = ");
        hex_to_bin_64(actual_res, bin_buffer);
        convert(bin_buffer);
        printf("\n\n\n");

        

        if (strcasecmp(actual_res, results[i]) != 0) {
            printf("my_res = %s\t expected_res = %s\n", actual_res, results[i]);
            return i + 1;
        }
    }
	return 0;
	
}
