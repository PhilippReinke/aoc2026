package helper

import "core:os"

read_stdin :: proc() -> string {
	data: [dynamic]byte
	buf: [4096]byte

	for {
		n, err := os.read(os.stdin, buf[:])
		append(&data, ..buf[:n])

		if err != nil || n == 0 {
			break
		}
	}

	return string(data[:])
}
