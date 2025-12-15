// 初始化示例数据
export function initDemoData() {
	// 检查是否已经初始化过
	const hasInit = uni.getStorageSync('hasInitDemo')
	if (hasInit) {
		console.log('演示数据已存在')
		return
	}
	
	// 初始化宝宝信息
	const babyInfo = {
		name: '小宝',
		birthDate: '2024-06-15',
		genderIndex: 0,
		photo: '' // 在实际应用中可以设置一个默认头像
	}
	
	// 初始化设置
	const settings = {
		webdavConfig: {
			serverUrl: '',
			username: '',
			password: '',
			uploadPath: '/baby-photos'
		},
		babyInfo: babyInfo,
		settings: {
			autoBackup: true,
			reminder: true,
			reminderTime: '20:00'
		}
	}
	
	// 初始化记录数据
	const moments = [
		{
			id: Date.now() - 86400000 * 7,
			date: getDateString(7), // 7天前
			mood: '😊 开心',
			mediaType: 'image',
			mediaUrl: '/static/home-active.png', // 使用项目中已有的图片
			diary: '今天宝宝第一次尝试爬行,虽然只爬了几步,但是看到小家伙的努力,真的很感动!',
			createTime: new Date(Date.now() - 86400000 * 7).toISOString()
		},
		{
			id: Date.now() - 86400000 * 5,
			date: getDateString(5), // 5天前
			mood: '😍 兴奋',
			mediaType: 'image',
			mediaUrl: '/static/moments-active.png',
			diary: '宝宝今天看到小狗特别兴奋,一直咯咯笑个不停。',
			createTime: new Date(Date.now() - 86400000 * 5).toISOString()
		},
		{
			id: Date.now() - 86400000 * 3,
			date: getDateString(3), // 3天前
			mood: '😴 困倦',
			mediaType: 'image',
			mediaUrl: '/static/timeline-active.png',
			diary: '下午睡觉时间到了,小家伙揉着眼睛,看起来困困的样子真可爱。',
			createTime: new Date(Date.now() - 86400000 * 3).toISOString()
		},
		{
			id: Date.now() - 86400000 * 2,
			date: getDateString(2), // 2天前
			mood: '😋 满足',
			mediaType: 'image',
			mediaUrl: '/static/settings-active.png',
			diary: '第一次尝试吃辅食,表情丰富极了!看样子很喜欢这个味道。',
			createTime: new Date(Date.now() - 86400000 * 2).toISOString()
		},
		{
			id: Date.now() - 86400000,
			date: getDateString(1), // 昨天
			mood: '🤔 好奇',
			mediaType: 'image',
			mediaUrl: '/static/home.png',
			diary: '宝宝发现了镜子里的自己,好奇地盯着看了好久,还伸手去摸。',
			createTime: new Date(Date.now() - 86400000).toISOString()
		},
		{
			id: Date.now(),
			date: getDateString(0), // 今天
			mood: '😊 开心',
			mediaType: 'image',
			mediaUrl: '/static/moments.png',
			diary: '今天天气很好,带宝宝去公园玩,小家伙开心极了!',
			createTime: new Date().toISOString()
		}
	]
	
	// 保存数据到本地存储
	try {
		uni.setStorageSync('babyTimeSettings', settings)
		uni.setStorageSync('babyMoments', moments)
		uni.setStorageSync('hasInitDemo', true)
		console.log('演示数据初始化成功!')
		return true
	} catch (e) {
		console.error('初始化数据失败:', e)
		return false
	}
}

// 获取指定天数前的日期字符串
function getDateString(daysAgo) {
	const date = new Date()
	date.setDate(date.getDate() - daysAgo)
	const year = date.getFullYear()
	const month = String(date.getMonth() + 1).padStart(2, '0')
	const day = String(date.getDate()).padStart(2, '0')
	return `${year}-${month}-${day}`
}

// 清除演示数据(用于测试)
export function clearDemoData() {
	try {
		uni.removeStorageSync('babyTimeSettings')
		uni.removeStorageSync('babyMoments')
		uni.removeStorageSync('hasInitDemo')
		console.log('演示数据已清除!')
		return true
	} catch (e) {
		console.error('清除数据失败:', e)
		return false
	}
}
