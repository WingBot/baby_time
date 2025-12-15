<template>
	<view class="container">
		<!-- 宝宝信息卡片 -->
		<view class="baby-info-card" v-if="babyInfo.name">
			<view class="baby-header">
				<image 
					v-if="babyInfo.photo" 
					:src="babyInfo.photo" 
					class="baby-avatar"
					mode="aspectFill"
				/>
				<view class="baby-details">
					<text class="baby-name">{{ babyInfo.name }}</text>
					<text class="baby-age">{{ babyAge }}</text>
					<text class="total-days">已记录 {{ totalDays }} 天</text>
				</view>
			</view>
		</view>
		
		<!-- 筛选器 -->
		<view class="filter-section">
			<view class="filter-tabs">
				<view 
					class="filter-tab" 
					:class="{ active: currentFilter === 'all' }"
					@click="setFilter('all')"
				>
					全部
				</view>
				<view 
					class="filter-tab" 
					:class="{ active: currentFilter === 'month' }"
					@click="setFilter('month')"
				>
					本月
				</view>
				<view 
					class="filter-tab" 
					:class="{ active: currentFilter === 'week' }"
					@click="setFilter('week')"
				>
					本周
				</view>
			</view>
			
			<view class="view-mode">
				<text class="mode-btn" :class="{ active: viewMode === 'timeline' }" @click="setViewMode('timeline')">时间线</text>
				<text class="mode-btn" :class="{ active: viewMode === 'album' }" @click="setViewMode('album')">相册</text>
			</view>
		</view>
		
		<!-- 时间线视图 -->
		<view class="timeline-view" v-if="viewMode === 'timeline'">
			<view class="timeline-container">
				<view 
					class="timeline-item" 
					v-for="(moment, index) in filteredMoments" 
					:key="moment.id"
					:class="{ 'timeline-item-left': index % 2 === 0, 'timeline-item-right': index % 2 === 1 }"
				>
					<view class="timeline-content">
						<view class="timeline-date">
							<text class="date-day">{{ getDay(moment.date) }}</text>
							<text class="date-month">{{ getMonth(moment.date) }}</text>
						</view>
						
						<view class="timeline-media">
							<image 
								v-if="moment.mediaType === 'image'" 
								:src="moment.mediaUrl" 
								class="timeline-image"
								mode="aspectFill"
								@click="previewImage(moment.mediaUrl)"
							/>
							<video 
								v-else-if="moment.mediaType === 'video'" 
								:src="moment.mediaUrl" 
								class="timeline-video"
								controls
							/>
						</view>
						
						<view class="timeline-info">
							<text class="timeline-mood">{{ moment.mood }}</text>
							<text class="timeline-diary" v-if="moment.diary">{{ moment.diary }}</text>
							<text class="timeline-time">{{ formatTime(moment.date) }}</text>
						</view>
					</view>
					
					<view class="timeline-dot"></view>
				</view>
			</view>
		</view>
		
		<!-- 相册视图 -->
		<view class="album-view" v-if="viewMode === 'album'">
			<view class="album-grid">
				<view 
					class="album-item" 
					v-for="moment in filteredMoments" 
					:key="moment.id"
					@click="viewMomentDetail(moment)"
				>
					<image 
						v-if="moment.mediaType === 'image'" 
						:src="moment.mediaUrl" 
						class="album-image"
						mode="aspectFill"
					/>
					<video 
						v-else-if="moment.mediaType === 'video'" 
						:src="moment.mediaUrl" 
						class="album-video"
					/>
					<view class="album-overlay">
						<text class="album-date">{{ formatDate(moment.date) }}</text>
						<text class="album-mood">{{ moment.mood }}</text>
					</view>
				</view>
			</view>
		</view>
		
		<!-- 空状态 -->
		<view class="empty-state" v-if="filteredMoments.length === 0">
			<text class="empty-icon">📸</text>
			<text class="empty-text">还没有记录任何时刻</text>
			<text class="empty-subtext">去点点滴滴页面添加一些美好回忆吧</text>
		</view>
		
		<!-- 统计信息 -->
		<view class="stats-section" v-if="momentsList.length > 0">
			<view class="section-title">成长统计</view>
			<view class="stats-grid">
				<view class="stat-item">
					<text class="stat-number">{{ momentsList.length }}</text>
					<text class="stat-label">总记录数</text>
				</view>
				<view class="stat-item">
					<text class="stat-number">{{ imageCount }}</text>
					<text class="stat-label">照片数量</text>
				</view>
				<view class="stat-item">
					<text class="stat-number">{{ videoCount }}</text>
					<text class="stat-label">视频数量</text>
				</view>
				<view class="stat-item">
					<text class="stat-number">{{ uniqueDays }}</text>
					<text class="stat-label">记录天数</text>
				</view>
			</view>
		</view>
		
		<!-- 生成画册按钮 -->
		<view class="generate-album" v-if="momentsList.length > 0">
			<button class="btn-primary album-btn" @click="generateAlbum">
				<text class="btn-icon">📖</text>
				<text class="btn-text">生成成长画册</text>
			</button>
		</view>
	</view>
</template>

<script>
	export default {
		data() {
			return {
				babyInfo: {},
				momentsList: [],
				currentFilter: 'all',
				viewMode: 'timeline',
				filteredMoments: []
			}
		},
		computed: {
			babyAge() {
				if (!this.babyInfo.birthDate) return ''
				
				const birthDate = new Date(this.babyInfo.birthDate)
				const now = new Date()
				const diffTime = now - birthDate
				const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))
				
				if (diffDays < 30) {
					return `${diffDays}天`
				} else if (diffDays < 365) {
					const months = Math.floor(diffDays / 30)
					return `${months}个月`
				} else {
					const years = Math.floor(diffDays / 365)
					const months = Math.floor((diffDays % 365) / 30)
					return `${years}岁${months}个月`
				}
			},
			
			totalDays() {
				if (!this.babyInfo.birthDate) return 0
				
				const birthDate = new Date(this.babyInfo.birthDate)
				const now = new Date()
				return Math.floor((now - birthDate) / (1000 * 60 * 60 * 24))
			},
			
			imageCount() {
				return this.momentsList.filter(moment => moment.mediaType === 'image').length
			},
			
			videoCount() {
				return this.momentsList.filter(moment => moment.mediaType === 'video').length
			},
			
			uniqueDays() {
				const dates = this.momentsList.map(moment => moment.date)
				return [...new Set(dates)].length
			}
		},
		onLoad() {
			this.loadData()
		},
		onShow() {
			this.loadData()
		},
		methods: {
			loadData() {
				// 加载宝宝信息
				const settings = uni.getStorageSync('babyTimeSettings')
				if (settings && settings.babyInfo) {
					this.babyInfo = settings.babyInfo
				}
				
				// 加载记录
				const moments = uni.getStorageSync('babyMoments') || []
				this.momentsList = moments.sort((a, b) => new Date(a.date) - new Date(b.date))
				
				this.applyFilter()
			},
			
			setFilter(filter) {
				this.currentFilter = filter
				this.applyFilter()
			},
			
			setViewMode(mode) {
				this.viewMode = mode
			},
			
			applyFilter() {
				const now = new Date()
				let filtered = [...this.momentsList]
				
				switch (this.currentFilter) {
					case 'week':
						const weekAgo = new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000)
						filtered = filtered.filter(moment => new Date(moment.date) >= weekAgo)
						break
					case 'month':
						const monthAgo = new Date(now.getTime() - 30 * 24 * 60 * 60 * 1000)
						filtered = filtered.filter(moment => new Date(moment.date) >= monthAgo)
						break
					case 'all':
					default:
						break
				}
				
				this.filteredMoments = filtered
			},
			
			getDay(dateString) {
				const date = new Date(dateString)
				return date.getDate()
			},
			
			getMonth(dateString) {
				const date = new Date(dateString)
				const months = ['1月', '2月', '3月', '4月', '5月', '6月', '7月', '8月', '9月', '10月', '11月', '12月']
				return months[date.getMonth()]
			},
			
			formatDate(dateString) {
				const date = new Date(dateString)
				const now = new Date()
				const diffTime = now - date
				const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))
				
				if (diffDays === 0) {
					return '今天'
				} else if (diffDays === 1) {
					return '昨天'
				} else if (diffDays < 7) {
					return `${diffDays}天前`
				} else {
					return `${date.getMonth() + 1}月${date.getDate()}日`
				}
			},
			
			formatTime(dateString) {
				const date = new Date(dateString)
				return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`
			},
			
			previewImage(imageUrl) {
				uni.previewImage({
					urls: [imageUrl],
					current: imageUrl
				})
			},
			
			viewMomentDetail(moment) {
				// 可以跳转到详情页面
				console.log('查看详情:', moment)
			},
			
			generateAlbum() {
				if (this.momentsList.length === 0) {
					uni.showToast({
						title: '还没有记录任何时刻',
						icon: 'none'
					})
					return
				}
				
				uni.showLoading({
					title: '生成画册中...'
				})
				
				// 模拟生成画册过程
				setTimeout(() => {
					uni.hideLoading()
					uni.showModal({
						title: '画册生成成功',
						content: `已为${this.babyInfo.name}生成了包含${this.momentsList.length}条记录的成长画册！`,
						showCancel: false,
						success: () => {
							// 这里可以实现分享或保存画册的功能
							console.log('画册生成完成')
						}
					})
				}, 2000)
			}
		}
	}
</script>

<style scoped>
	.baby-info-card {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		border-radius: 20rpx;
		padding: 30rpx;
		margin-bottom: 30rpx;
		color: white;
	}
	
	.baby-header {
		display: flex;
		align-items: center;
	}
	
	.baby-avatar {
		width: 100rpx;
		height: 100rpx;
		border-radius: 50rpx;
		margin-right: 20rpx;
		border: 3rpx solid rgba(255, 255, 255, 0.3);
	}
	
	.baby-details {
		flex: 1;
	}
	
	.baby-name {
		font-size: 36rpx;
		font-weight: bold;
		display: block;
		margin-bottom: 8rpx;
	}
	
	.baby-age {
		font-size: 28rpx;
		opacity: 0.9;
		display: block;
		margin-bottom: 5rpx;
	}
	
	.total-days {
		font-size: 24rpx;
		opacity: 0.8;
	}
	
	.filter-section {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 30rpx;
		padding: 0 10rpx;
	}
	
	.filter-tabs {
		display: flex;
		gap: 20rpx;
	}
	
	.filter-tab {
		padding: 15rpx 25rpx;
		background: white;
		border-radius: 25rpx;
		font-size: 26rpx;
		color: #666;
		border: 2rpx solid #e0e0e0;
	}
	
	.filter-tab.active {
		background: #667eea;
		color: white;
		border-color: #667eea;
	}
	
	.view-mode {
		display: flex;
		gap: 15rpx;
	}
	
	.mode-btn {
		padding: 10rpx 20rpx;
		font-size: 24rpx;
		color: #666;
		border-radius: 20rpx;
		background: white;
		border: 2rpx solid #e0e0e0;
	}
	
	.mode-btn.active {
		background: #667eea;
		color: white;
		border-color: #667eea;
	}
	
	.timeline-view {
		margin-bottom: 40rpx;
	}
	
	.timeline-container {
		position: relative;
		padding-left: 60rpx;
	}
	
	.timeline-container::before {
		content: '';
		position: absolute;
		left: 30rpx;
		top: 0;
		bottom: 0;
		width: 4rpx;
		background: linear-gradient(to bottom, #667eea, #764ba2);
	}
	
	.timeline-item {
		position: relative;
		margin-bottom: 40rpx;
	}
	
	.timeline-item-left .timeline-content {
		margin-right: 0;
	}
	
	.timeline-item-right .timeline-content {
		margin-left: 0;
	}
	
	.timeline-content {
		background: white;
		border-radius: 16rpx;
		padding: 20rpx;
		box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.1);
		position: relative;
	}
	
	.timeline-date {
		position: absolute;
		left: -80rpx;
		top: 20rpx;
		background: #667eea;
		color: white;
		border-radius: 12rpx;
		padding: 10rpx 15rpx;
		text-align: center;
		min-width: 60rpx;
	}
	
	.date-day {
		font-size: 24rpx;
		font-weight: bold;
		display: block;
	}
	
	.date-month {
		font-size: 20rpx;
		opacity: 0.9;
	}
	
	.timeline-media {
		margin-bottom: 15rpx;
	}
	
	.timeline-image {
		width: 100%;
		max-height: 300rpx;
		border-radius: 12rpx;
	}
	
	.timeline-video {
		width: 100%;
		max-height: 300rpx;
		border-radius: 12rpx;
	}
	
	.timeline-info {
		padding-top: 15rpx;
		border-top: 1rpx solid #f0f0f0;
	}
	
	.timeline-mood {
		font-size: 28rpx;
		color: #333;
		display: block;
		margin-bottom: 8rpx;
	}
	
	.timeline-diary {
		font-size: 26rpx;
		color: #666;
		line-height: 1.5;
		display: block;
		margin-bottom: 8rpx;
	}
	
	.timeline-time {
		font-size: 22rpx;
		color: #999;
	}
	
	.timeline-dot {
		position: absolute;
		left: -45rpx;
		top: 30rpx;
		width: 20rpx;
		height: 20rpx;
		background: #667eea;
		border-radius: 50%;
		border: 4rpx solid white;
		box-shadow: 0 0 0 2rpx #667eea;
	}
	
	.album-view {
		margin-bottom: 40rpx;
	}
	
	.album-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 15rpx;
	}
	
	.album-item {
		position: relative;
		aspect-ratio: 1;
		border-radius: 12rpx;
		overflow: hidden;
		box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.1);
	}
	
	.album-image,
	.album-video {
		width: 100%;
		height: 100%;
	}
	
	.album-overlay {
		position: absolute;
		bottom: 0;
		left: 0;
		right: 0;
		background: linear-gradient(transparent, rgba(0, 0, 0, 0.7));
		padding: 20rpx 15rpx 15rpx;
		color: white;
	}
	
	.album-date {
		font-size: 22rpx;
		display: block;
		margin-bottom: 5rpx;
	}
	
	.album-mood {
		font-size: 20rpx;
		opacity: 0.9;
	}
	
	.empty-state {
		text-align: center;
		padding: 100rpx 40rpx;
	}
	
	.empty-icon {
		font-size: 120rpx;
		display: block;
		margin-bottom: 30rpx;
	}
	
	.empty-text {
		font-size: 32rpx;
		color: #333;
		display: block;
		margin-bottom: 15rpx;
	}
	
	.empty-subtext {
		font-size: 28rpx;
		color: #666;
	}
	
	.stats-section {
		margin-bottom: 40rpx;
	}
	
	.section-title {
		font-size: 32rpx;
		font-weight: bold;
		color: #333;
		margin-bottom: 20rpx;
	}
	
	.stats-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 15rpx;
	}
	
	.stat-item {
		background: white;
		border-radius: 12rpx;
		padding: 25rpx 15rpx;
		text-align: center;
		box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.1);
	}
	
	.stat-number {
		font-size: 36rpx;
		font-weight: bold;
		color: #667eea;
		display: block;
		margin-bottom: 8rpx;
	}
	
	.stat-label {
		font-size: 22rpx;
		color: #666;
	}
	
	.generate-album {
		margin-top: 40rpx;
	}
	
	.album-btn {
		width: 100%;
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		color: white;
		border-radius: 50rpx;
		padding: 25rpx;
		font-size: 32rpx;
		border: none;
		display: flex;
		align-items: center;
		justify-content: center;
		box-shadow: 0 4rpx 12rpx rgba(102, 126, 234, 0.3);
	}
	
	.btn-icon {
		font-size: 36rpx;
		margin-right: 15rpx;
	}
	
	.btn-text {
		font-weight: bold;
	}
</style>