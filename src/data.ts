export const pipeline = [
  { name: '线索', count: 126, amount: '—', tone: 'slate' },
  { name: '客户', count: 84, amount: '—', tone: 'blue' },
  { name: '商机', count: 38, amount: '$1.28M', tone: 'cyan' },
  { name: '报价', count: 24, amount: '$830K', tone: 'teal' },
  { name: '订单', count: 11, amount: '$412K', tone: 'green' },
  { name: '回款', count: 8, amount: '$286K', tone: 'gold' },
]

export const priorities = [
  { company: 'Nordlicht GmbH', country: 'DE', contact: 'Lena Vogel', action: '确认 C23 报价有效期', time: '16:30', score: 96, risk: '高意向' },
  { company: 'Arden Supply Co.', country: 'US', contact: 'James Miller', action: '发送新品样品清单', time: '21:00', score: 91, risk: '复购窗口' },
  { company: 'Casa Uno S.L.', country: 'ES', contact: 'Lucía Martín', action: '回复交期与包装要求', time: '17:00', score: 87, risk: '待回复' },
  { company: 'Gulf Meridian LLC', country: 'AE', contact: 'Omar Khan', action: '跟进逾期定金', time: '14:00', score: 79, risk: '回款风险' },
]

export const activities = [
  { icon: 'mail', title: 'Nordlicht 回复了报价邮件', detail: '询问 2,000 件的阶梯价格', time: '12 分钟前' },
  { icon: 'spark', title: 'AI 识别到一组相似线索', detail: '2 条记录可能属于 Arden Supply Co.', time: '28 分钟前' },
  { icon: 'deal', title: 'Casa Uno 商机推进', detail: '需求确认 → 方案报价', time: '1 小时前' },
  { icon: 'task', title: '样品寄送任务即将到期', detail: '负责人：陈薇 · 今天 18:00', time: '2 小时前' },
]

export const leads = [
  { company: 'Atlas Retail Group', country: '英国', source: '官网询盘', product: 'C23 智能温控器', owner: '待分配', status: '新线索', score: 92 },
  { company: 'Mirae Living', country: '韩国', source: '展会', product: 'H8 空气净化器', owner: '陈薇', status: '已联系', score: 86 },
  { company: 'Sol y Mar S.A.', country: '墨西哥', source: 'Alibaba', product: 'P12 便携电源', owner: '周凯', status: '跟进中', score: 81 },
  { company: 'Baltic Home OÜ', country: '爱沙尼亚', source: '客户转介绍', product: 'C23 智能温控器', owner: '陈薇', status: '待转化', score: 77 },
]

export const customers = [
  { company: 'Nordlicht GmbH', country: '德国', level: 'A', owner: '陈薇', value: '$186,420', last: '今天', health: 94 },
  { company: 'Arden Supply Co.', country: '美国', level: 'A', owner: '周凯', value: '$142,800', last: '昨天', health: 89 },
  { company: 'Casa Uno S.L.', country: '西班牙', level: 'B', owner: '陈薇', value: '$78,200', last: '3 天前', health: 82 },
  { company: 'Gulf Meridian LLC', country: '阿联酋', level: 'B', owner: '林森', value: '$63,500', last: '12 天前', health: 61 },
]

export const opportunities = [
  { company: 'Nordlicht GmbH', name: 'Q3 智能家居采购', stage: '商务谈判', value: '$128,000', probability: 82, close: '8月 20日' },
  { company: 'Casa Uno S.L.', name: '门店空气净化项目', stage: '方案报价', value: '$86,500', probability: 64, close: '9月 5日' },
  { company: 'Arden Supply Co.', name: '秋季新品补货', stage: '需求确认', value: '$54,800', probability: 46, close: '9月 18日' },
  { company: 'Mirae Living', name: '首尔旗舰店试单', stage: '初步接触', value: '$32,000', probability: 28, close: '10月 2日' },
]
