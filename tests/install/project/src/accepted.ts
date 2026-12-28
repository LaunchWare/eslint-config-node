export const greeting = "Hello"

// Early versions of ESLint 9 report method overloads as duplicates.
export class Reader {
  read(value: string): string
  read(value: number): number
  read(value: string | number): string | number {
    return value
  }
}
