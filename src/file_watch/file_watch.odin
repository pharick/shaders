package file_watch

import "base:runtime"
import "core:os"
import "core:strings"
import "core:time"

File_Watcher :: struct {
	allocator:  runtime.Allocator,
	path:       string,
	last_write: time.Time,
}

make_watcher :: proc(allocator := context.allocator) -> File_Watcher {
	return {allocator = allocator}
}

delete_watcher :: proc(watch: ^File_Watcher) {
	assert(watch.allocator.procedure != nil, "File_Watcher must be created with make_watcher")

	delete(watch.path, watch.allocator)
}

set_path :: proc(watch: ^File_Watcher, path: string, loc := #caller_location) {
	assert(watch.allocator.procedure != nil, "File_Watcher must be created with make_watcher")

	new_path := strings.clone(path, watch.allocator, loc)
	delete(watch.path, watch.allocator)
	watch.path = new_path
	watch.last_write = {}
}

poll_change :: proc(watch: ^File_Watcher) -> bool {
	new_last_write, err := os.modification_time_by_path(watch.path)
	if err != nil {
		return false
	}
	if new_last_write == watch.last_write {
		return false
	}
	watch.last_write = new_last_write
	return true
}
