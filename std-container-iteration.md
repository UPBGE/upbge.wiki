All std container iteration which not modify the container and doesn't request the index should be write:
```
for (std::container<Type>::iterator it = container.begin(), end = container.end(); it != end; ++it) {

}
```

Where `end` is defined at the beginning to avoid call `container.end()` for every iteration.

If the iteration may remove elements of the container, the loop will be:
```
for (std::container<Type>::iterator it = container.begin(); it != end;) {
    if (conditionToRemove) {
        container.erase(it++);
    else {
        ++it;
    }
}
```
Contrary to before `end` **MUST** be not defined at the beginning then constant, because some container can be reallocated when erasing an element.