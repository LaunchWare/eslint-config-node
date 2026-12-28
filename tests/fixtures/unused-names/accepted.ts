// A parameter, a caught error and an array destructuring element
export const respond = (status: number, _request: Request) => status

export const parse = (text: string): unknown => {
  try {
    return JSON.parse(text)
  } catch (_error) {
    return undefined
  }
}

export const second = (pair: [string, string]) => {
  const [_first, last] = pair
  return last
}
