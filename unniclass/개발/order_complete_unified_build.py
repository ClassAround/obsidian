import re, sys
D="/Users/strategy_titan/Downloads/order_complete_unified/"
src={"en":"order_complete_unified(영문).html","cn":"order_complete_unified(간체).html","tw":"order_complete_unified(번체).html"}
LOGIN={
 "en":("YOUR LOGIN","Email","Your account is ready. Choose a password to finish setting it up.","Set my password","This link works for 7 days. If it expires, use Forgot password on the login page.","Temporary password","Log in with this password, then set your own from My Page."),
 "cn":("登录信息","邮箱","账户已经开好了。设置一个密码就完成了。","设置我的密码","此链接 7 天内有效。过期后，请在登录页点“忘记密码”。","临时密码","请用这个密码登录，再到“我的页面”设置您自己的密码。"),
 "tw":("登入資訊","電子郵件","帳號已經開好了。設定一組密碼就完成了。","設定我的密碼","此連結 7 天內有效。過期後，請在登入頁點「忘記密碼」。","臨時密碼","請用這組密碼登入，再到「我的頁面」設定您自己的密碼。"),
}
def login_block(l, font):
    t=LOGIN[l]
    lbl='padding:6px 0;font-size:13px;color:#8d8b94;white-space:nowrap'
    val='padding:6px 0;font-size:13px;color:#ffffff;word-break:break-all'
    head=f'''<tr><td style="padding:16px 44px 0">
<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="border:1px solid #2a2930;border-radius:14px;background:#18181b;font-family:{font}" width="100%">
<tr><td style="padding:16px 18px">
<div style="font-size:10.5px;font-weight:700;letter-spacing:.14em;color:#77757e">{t[0]}</div>
<table border="0" cellpadding="0" cellspacing="0" role="presentation" width="100%" style="margin-top:8px">
<tr><td style="{lbl}">{t[1]}</td><td align="right" style="{val}">{{{{ person.email }}}}</td></tr>'''
    tail='</td></tr>\n</table>\n</td></tr>'
    a=head+f'''
</table>
<div style="margin-top:10px;font-size:13.5px;line-height:1.6;color:#a9a7b0">{t[2]}</div>
<table border="0" cellpadding="0" cellspacing="0" role="presentation" style="margin-top:12px"><tr><td style="border-radius:999px;background:#ffffff"><a href="{{{{ event.setPasswordUrl }}}}" target="_blank" style="display:inline-block;padding:11px 22px;font-size:14px;font-weight:700;color:#1d1a2a;text-decoration:none;border-radius:999px">{t[3]}</a></td></tr></table>
<div style="margin-top:10px;font-size:12px;line-height:1.5;color:#6f6d76">{t[4]}</div>
'''+tail
    b=head+f'''
<tr><td style="{lbl}">{t[5]}</td><td align="right" style="{val};font-family:'SFMono-Regular',Menlo,Consolas,monospace">{{{{ event.tempPassword }}}}</td></tr>
</table>
<div style="margin-top:10px;font-size:13.5px;line-height:1.6;color:#a9a7b0">{t[6]}</div>
'''+tail
    return "{% if event.setPasswordUrl %}\n<!-- 처음 결제로 계정이 생긴 고객: 비밀번호 정하기 -->\n"+a+"\n{% elif event.tempPassword %}\n"+b+"\n{% endif %}\n"
def body(l):
    h=open(D+src[l],encoding="utf-8").read()
    b=h[h.index("<body"):h.index("</body>")]
    b=b[b.index(">")+1:]
    font=re.search(r"font-family:([^;\"]+)",b[b.index("YOUR ORDER") if l=="en" else b.index("1. "):]).group(1) if False else None
    # 이름
    if l=="en":
        b=b.replace("<!-- {{ 고객 이름 }} -->Hi Minkyung, your payment is complete.","{% if first_name %}Hi {{ first_name }}, your payment is complete.{% else %}Your payment is complete.{% endif %}")
    else:
        b=b.replace("<!-- {{ 고객 이름 }} -->민경您好，","{% if first_name %}{{ first_name }}您好，{% endif %}")
    b=re.sub(r"<!-- \{\{ 상품명 \}\} -->[^<]*",'{{ event.courseTitle|default:"UnniClass" }}',b)
    b=re.sub(r"<!-- \{\{ 금액 \}\} -->[^<]*",'{{ event.amount|floatformat:2 }} {{ event.currency|default:"USD" }}',b)
    b=re.sub(r"<!-- \{\{ 결제일 \}\} -->[^<]*",'{{ event.orderDate }}' if l=="en" else '{% now "Y年n月j日" %}',b)
    b=re.sub(r"<!-- \{\{ 주문번호 \}\} -->[^<]*",'{{ event.orderId }}',b)
    b=b.replace('<a href="#" style="color:#77757e">Unsubscribe</a>','{% unsubscribe %}')
    b=re.sub(r"<!-- \[반복\][^>]*-->|<!-- \[반복 끝\] -->","",b)
    fm=re.search(r'<tr><td align="center" style="padding:26px 44px 0;font-family:([^"]+)">',b).group(1)
    i=b.index("<!-- 3. 버튼")
    def temp_line(l):
        t=LOGIN[l]
        return '{% if not event.setPasswordUrl and event.tempPassword %}<p style="margin:14px 0 0;font-family:'+fm+';font-size:13px;line-height:1.6;color:#a9a7b0">'+t[5]+': <span style="font-family:\'SFMono-Regular\',Menlo,Consolas,monospace;color:#ffffff">{{ event.tempPassword }}</span></p>{% endif %}'
    import re as _re
    for url in set(_re.findall(r'https://unniclass\.com/[^"<\s]*login\?redirectTo=[^"<\s]*', b)):
        b=b.replace(url, '{% if event.setPasswordUrl %}{{ event.setPasswordUrl }}{% else %}'+url+'{% endif %}')
    j=b.index("</td></tr>", b.index("<!-- 3. 버튼"))
    b=b[:j]+temp_line(l)+"\n"+b[j:]
    for k in ["고객 이름","상품명","금액","결제일","주문번호","Minkyung","민경","pi_3U"]:
        if k in b: print("남음",l,k,file=sys.stderr)
    return b
en=open(D+src["en"],encoding="utf-8").read()
head=en[:en.index("<body")]
head=re.sub(r"<!--.*?-->","",head,flags=re.S).replace("<title>Your payment is complete</title>","<title>{% if event.locale == \"zh-cn\" or event.locale == \"zh-tw\" %}付款完成{% else %}Your payment is complete{% endif %}</title>")
out=head+'<body style="margin:0;padding:0;background:#0b0b0c">\n{% if event.locale == "zh-cn" %}'+body("cn")+'{% elif event.locale == "zh-tw" %}'+body("tw")+'{% else %}'+body("en")+'{% endif %}\n</body>\n</html>\n'
open("/private/tmp/claude-501/s/406587318197/scratchpad/kl/unified.html","w",encoding="utf-8").write(out)
print(len(out), out.count("{% if"), out.count("{% endif"))
