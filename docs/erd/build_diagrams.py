"""Build editable SVG diagrams from the course-level model."""
from html import escape
from pathlib import Path

OUT = Path(__file__).resolve().parent
ENTITIES = {
    'User': ('*user_id','first_name','last_name','email','password_hash','phone','role'),
    'Category': ('*category_id','category_name'),
    'Supplier': ('*supplier_id','supplier_name','email','phone','address'),
    'Product': ('*product_id','product_name','description','price','stock_quantity','reorder_level','min_players',
                'max_players','min_age','play_time','image_path','is_active'),
    'Cart': ('*cart_id',),
    'Order': ('*order_id','order_date','shipping_address','order_status','applied_discount_percent','applied_code'),
    'Payment': ('*payment_id','~payment_method','payment_date','amount','payment_status'),
    'Promo code': ('*promo_id','code','discount_percent','start_date','end_date','is_active'),
    'Supplier order': ('*supplier_order_id','order_date','received_date','~status'),
    'Selects': ('quantity',),
    'Purchases': ('quantity','unit_price','purchased_name'),
    'Replenishes': ('quantity','unit_cost','cost_source'),
}
RELATIONS = {
    'users': 'PK user_id; UQ email; first_name; last_name; password_hash; phone; role; FK/UQ supplier_id → suppliers',
    'categories': 'PK category_id; UQ category_name',
    'suppliers': 'PK supplier_id; supplier_name; email; phone; address',
    'products': 'PK product_id; FK category_id → categories; product_name; description; price; stock_quantity; reorder_level; min_players; max_players; min_age; play_time; image_path; is_active',
    'product_suppliers': 'PK/FK product_id → products; PK/FK supplier_id → suppliers; unit_cost; is_available',
    'carts': 'PK cart_id; FK/UQ customer_id → users',
    'cart_items': 'PK/FK cart_id → carts; PK/FK product_id → products; quantity',
    'orders': 'PK order_id; FK customer_id → users; FK promo_id → promo_codes; order_date; shipping_address; order_status; applied_discount_percent; applied_code',
    'order_items': 'PK/FK order_id → orders; PK/FK product_id → products; quantity; unit_price; purchased_name',
    'payments': 'PK payment_id; FK/UQ order_id → orders; payment_method (virtual); payment_date; amount; payment_status',
    'promo_codes': 'PK promo_id; UQ code; discount_percent; start_date; end_date; is_active',
    'supplier_orders': 'PK supplier_order_id; FK supplier_id → suppliers; FK created_by_admin_id → users; FK received_by_admin_id → users; order_date; FK approved_by_supplier_id → users; approved_at; received_date; status (virtual)',
    'supplier_order_items': 'PK/FK supplier_order_id → supplier_orders; PK/FK product_id → products; quantity; unit_cost; cost_source',
    'supplier_account_access': 'PK/FK user_id → users; PK/FK supplier_id → suppliers',
}


def label(x,y,s,kind='',anchor='middle'):
    return f'<text x="{x}" y="{y}" class="{kind}" text-anchor="{anchor}">{escape(s)}</text>'


def svg(file,w,h,parts):
    data = f"""<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
    <style>
    text {{font:16px 'Segoe UI',sans-serif;fill:#252551}} .title {{font-size:32px;font-weight:700}}
    .bold {{font-weight:700}} .key {{text-decoration:underline}} .caption {{font-size:14px;fill:#47416b}}
    .entity {{fill:#eee7ff;stroke:#543993;stroke-width:2}} .relationship {{fill:#fff0d7;stroke:#805317;stroke-width:2}}
    .derived {{stroke-dasharray:5 4}} .attribute {{fill:white;stroke:#55487c;stroke-width:1.5}} .wire {{fill:none;stroke:#444365;stroke-width:1.6}}
    </style><rect width="100%" height="100%" fill="#fdfbff"/>""" + ''.join(parts) + '</svg>'
    (OUT/file).write_text(data + '\n', encoding='utf-8', newline='\n')


def shape(x,y,name,relationship=False):
    outline = (f'<polygon class="relationship" points="{x-69},{y} {x},{y-35} {x+69},{y} {x},{y+35}"/>'
               if relationship else f'<rect class="entity" x="{x-86}" y="{y-23}" width="172" height="46"/>')
    return outline + label(x,y+5,name,'bold')


def line(points):
    return '<polyline class="wire" points="' + ' '.join(f'{x},{y}' for x,y in points) + '"/>'


def segment(start,end,total=False):
    x1,y1=start
    x2,y2=end
    if not total:
        return line([start,end])
    length=((x2-x1)**2+(y2-y1)**2)**.5
    dx,dy=3*(y2-y1)/length,3*(x1-x2)/length
    return line([(x1+dx,y1+dy),(x2+dx,y2+dy)]) + line([(x1-dx,y1-dy),(x2-dx,y2-dy)])


def overview():
    out=[label(34,48,'BoardGame Haven | Conceptual ERD','title','start'),
         label(34,77,'Chen notation · 1/M/N mark maxima · double lines mark total participation · attribute plates accompany this overview','caption','start')]
    entities = {'Supplier':(145,140),'Category':(550,140),'User':(980,140),'Supplier order':(145,430),
                'Product':(550,430),'Cart':(980,430),'Order':(980,730),'Payment':(550,730),'Promo code':(980,1030)}
    relations = [
        ('Order sent to',(145,285),(145,163),(145,407),False,True,'1','N'),
        ('Classifies',(550,285),(550,163),(550,407),False,True,'1','N'),
        ('Owns cart',(980,285),(980,163),(980,407),False,True,'1','1'),
        ('Supplies',(350,183),(213,155),(511,410),False,False,'M','N'),
        ('Replenishes',(350,430),(231,430),(464,430),True,False,'M','N'),
        ('Selects',(765,430),(636,430),(894,430),False,False,'N','M'),
        ('Purchases',(760,565),(592,453),(906,707),False,True,'N','M'),
        ('Pays for',(765,730),(636,730),(894,730),True,False,'1','1'),
        ('Redeems',(980,880),(980,753),(980,1007),False,False,'N','1'),
    ]
    for name,(x,y),a,b,ta,tb,ma,mb in relations:
        def rim(other):
            dx,dy=other[0]-x,other[1]-y
            f=1/(abs(dx)/69+abs(dy)/35)
            return x+f*dx,y+f*dy
        for point,total,maximum in ((a,ta,ma),(b,tb,mb)):
            out.append(segment(point,rim(point),total))
            midx=point[0]*.74+x*.26
            midy=point[1]*.74+y*.26
            out.append(label(midx+(14 if point[0]==x else 0),midy-9,maximum,'bold'))
        out.append(shape(x,y,name,True))
    out.extend([line([(1066,140),(1215,140),(1215,397)]),
                line([(1066,727),(1212,727),(1212,463)]),
                line([(1066,733),(1218,733),(1218,463)]),
                shape(1215,430,'Places order',True),label(1200,208,'1','bold'),label(1200,659,'N','bold')])
    out.extend(shape(x,y,name) for name,(x,y) in entities.items())
    out.extend([
        label(42,828,'Supplier order audit roles · repeated entities','bold','start'),
        shape(145,940,'User'), shape(666,940,'Supplier order'), shape(405,868,'Creates',True), shape(405,1012,'Receives',True),
        line([(231,930),(279,868),(336,868)]), line([(474,868),(527,868),(580,930)]),
        line([(231,950),(279,1012),(336,1012)]), line([(474,1012),(527,1012),(580,950)]),
        label(271,877,'1','bold'), label(539,877,'N','bold'), label(271,1004,'1','bold'), label(539,1004,'N','bold'),
        label(34,1080,'Customer accounts own carts and place orders. Admin accounts create and receive supplier orders. Older orders may lack audit attribution.','caption','start'),
        label(34,1104,'An order may have zero or one payment. A completed checkout creates one paid payment.','caption','start'),
        label(34,1128,'Each M:N relationship maps to a relation keyed by the two endpoint foreign keys.','caption','start'),
    ])
    svg('conceptual_erd.svg',1320,1154,out)


def attributes():
    names = list(ENTITIES)
    for page,index in enumerate(range(0,len(names),4),1):
        parts=[label(28,42,f'Chen attribute plates | {page} of 3','title','start'),
               label(28,70,'Underlining identifies primary keys. Dashed ovals mark derived values.','caption','start')]
        for slot,name in enumerate(names[index:index+4]):
            left=20+(slot%2)*640
            top=95+(slot//2)*280
            x,y=left+310,top+130
            attrs=ENTITIES[name]
            split=(len(attrs)+1)//2
            for j,a in enumerate(attrs):
                upper=j<split
                i=j if upper else j-split
                length=split if upper else len(attrs)-split
                spacing = min(153, 610 / max(1, length))
                xx=left+310+(i-(length-1)/2)*spacing
                yy=top+38 if upper else top+220
                parts.append(line([(x,y),(xx,yy)]))
                parts.append(f'<ellipse class="attribute {"derived" if a.startswith("~") else ""}" cx="{xx}" cy="{yy}" rx="{min(68,spacing/2-3)}" ry="22"/>')
                attribute=a.lstrip('*~')
                if len(attribute)>16 and '_' in attribute:
                    words=attribute.split('_')
                    cut=min(range(1,len(words)),key=lambda k:abs(len('_'.join(words[:k]))-len('_'.join(words[k:]))))
                    parts.extend([label(xx,yy-3,'_'.join(words[:cut])+'_','caption'),
                                  label(xx,yy+11,'_'.join(words[cut:]),'caption')])
                else:
                    parts.append(label(xx,yy+4,attribute,'key' if a.startswith('*') else 'caption'))
            parts.append(shape(x,y,name,name in ('Selects','Purchases','Replenishes')))
        svg(f'conceptual_attributes_{page}.svg',1300,660,parts)


def relational():
    parts=[label(28,42,'BoardGame Haven | Relational schema','title','start'),
           label(28,70,'PK primary key · FK foreign key · UQ additional candidate key · arrows name FK targets','caption','start')]
    for i,(name,fields) in enumerate(RELATIONS.items()):
        x=20+(i%4)*354
        y=95+(i//4)*244
        parts.append(f'<rect class="entity" x="{x}" y="{y}" width="338" height="228" rx="10"/>')
        parts.append(label(x+15,y+26,name,'bold','start'))
        for j,field in enumerate(fields.split('; ')):
            parts.append(label(x+15,y+47+j*14,field,'caption','start'))
    svg('relational_schema_diagram.svg',1430,1070,parts)


overview()
attributes()
relational()
