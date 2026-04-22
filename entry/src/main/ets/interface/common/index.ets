export interface DialogController {
  open: () => void;
  close: (backCall?: () => void) => void;
}

export interface Api<T> {
  code: number | string;
  msg: string;
  data: T;
}

export interface CommonImg {
  key: string;
  url: string;
  authority: string;
}


export interface IPage<T> {
  total: number;
  pages: number;
  size: number;
  current: number;
  records: T;
}

export interface IPagePaging {
  page: number;
  size: number;
}


export type CommonLoadMoreStatus = | 'loading' | 'done' | 'load'