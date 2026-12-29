# unniclass.com DNS 백업 (2026-12-29, 호스팅케이알 콘솔 목록 기준)

이전 전 네임서버: ns1~ns4.hosting.co.kr (호스팅케이알 IDC 기본). 콘솔 Total 20, 호스트 등록 0.
(참고: hosting.co.kr 존이 NS 응답에 ns1~5.linode.com 도 같이 내보냈음. 콘솔 목록에는 없음, .com 등록소는 hosting.co.kr 4개만)

| 유형 | 호스트 | 값 | TTL |
|---|---|---|---|
| A | @ | 216.150.1.1 | 180 |
| A | join | 76.76.21.21 | 180 |
| CNAME | 2hft4w6cgsck | gv-5nuczif7dahe3d.dv.googlehosted.com | 180 |
| CNAME | 73541865 | google.com | 3600 |
| CNAME | admin | 7728ced9daa0e6b2.vercel-dns-016.com | 180 |
| CNAME | auth | rfrkpsfnotjulhapzxik.supabase.co | 180 |
| CNAME | em5173 | u97716816.wl067.sendgrid.net | 180 |
| CNAME | s1._domainkey | s1.domainkey.u97716816.wl067.sendgrid.net | 180 |
| CNAME | s2._domainkey | s2.domainkey.u97716816.wl067.sendgrid.net | 180 |
| CNAME | test | 848fb00b653d12f1.vercel-dns-016.com | 180 |
| CNAME | test-admin | 7728ced9daa0e6b2.vercel-dns-016.com | 180 |
| CNAME | test-join | 848fb00b653d12f1.vercel-dns-016.com | 300 |
| CNAME | www | 848fb00b653d12f1.vercel-dns-016.com | 180 |
| MX | @ | 1 smtp.google.com | 180 |
| TXT | @ | google-site-verification=44YPMk5nXdaCj9GMMrJQuH2rhI4hggCUx2N1YHBr4dc | 180 |
| TXT | @ | google-site-verification=YiMVCRQ7s-KTEgwKDmC7FaF9mnY4aAjwF0J4gw_BPP0 | 180 |
| TXT | @ | google-site-verification=rqD5BkZTpCcOwAuPY6nQ-cA3vwh8VwExNxJlYe1qUBw | 180 |
| TXT | _acme-challenge.auth | FhqLi3Q4GmNBgx1FtCHcu24riSSW4pzlIGE1Xb6Qh7Y | 180 |
| TXT | _dmarc | v=DMARC1; p=none; | 180 |
| TXT | google._domainkey | v=DKIM1;k=rsa;p=MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCPZE2n6ofLH9QNpKjgS0TDFXouO3OXTynay/k18w1/Nq4c090VZpK3gczNcpjz58aws0SKlotjuLWczmoa8puoOM5PdASxV9++R836kfgbs8ne8ks6ZeGu68C+v6rhjhfIiY0iNq6RTe6fDo2WGNXujsZodPFmF8nDnzChzK+zaQIDAQAB | 180 |

Vercel 프로젝트에 붙은 주소(이전 뒤 Vercel 이 자동 응답): unni-class = unniclass.com, www(unniclass.com 으로 redirect), join, test, test-join / unni-class-admin = admin, test-admin
