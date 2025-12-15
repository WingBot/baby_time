<template>
	<view class="container">
		<!-- 欢迎区域 -->
		<view class="welcome-card">
			<view class="welcome-content">
				<view class="baby-info" v-if="babyInfo.name">
					<image 
						v-if="babyInfo.photo" 
						:src="babyInfo.photo" 
						class="baby-avatar"
						mode="aspectFill"
					/>
					<view class="baby-details">
						<text class="baby-name">{{ babyInfo.name }}</text>
						<text class="baby-age">{{ babyAge }}</text>
					</view>
				</view>
				<view v-else class="no-baby-info">
					<text class="welcome-text">欢迎使用宝宝时光</text>
					<text class="sub-text">请先完善宝宝信息</text>
				</view>
			</view>
		</view>
		
		<!-- 快速操作 -->
		<view class="quick-actions">
			<view class="action-item" @click="goToMoments">
				<view class="action-icon moments-icon">📸</view>
				<text class="action-text">记录点滴</text>
			</view>
			<view class="action-item" @click="goToTimeline">
				<view class="action-icon timeline-icon">📖</view>
				<text class="action-text">美好时刻</text>
			</view>
			<view class="action-item" @click="goToSettings">
				<view class="action-icon settings-icon">⚙️</view>
				<text class="action-text">设置</text>
			</view>
		</view>
		
		<!-- 最近记录 -->
		<view class="recent-section" v-if="recentMoments.length > 0">
			<view class="section-title">最近记录</view>
			<view class="moments-grid">
				<view 
					class="moment-item" 
					v-for="(moment, index) in recentMoments" 
					:key="index"
					@click="viewMoment(moment)"
				>
					<image 
						:src="moment.mediaType === 'image' ? moment.mediaUrl : moment.thumbnail" 
						class="moment-thumbnail"
						mode="aspectFill"
					/>
					<view class="moment-info">
						<text class="moment-date">{{ formatDate(moment.date) }}</text>
						<text class="moment-mood">{{ moment.mood }}</text>
					</view>
				</view>
			</view>
		</view>
		
		<!-- 统计信息 -->
		<view class="stats-section" v-if="babyInfo.name">
			<view class="section-title">成长统计</view>
			<view class="stats-grid">
				<view class="stat-item">
					<text class="stat-number">{{ totalMoments }}</text>
					<text class="stat-label">记录总数</text>
				</view>
				<view class="stat-item">
					<text class="stat-number">{{ totalDays }}</text>
					<text class="stat-label">成长天数</text>
				</view>
				<view class="stat-item">
					<text class="stat-number">{{ recentDays }}</text>
					<text class="stat-label">最近记录</text>
				</view>
			</view>
		</view>
	</view>
</template>

<script>
	export default {
		data() {
			return {
				babyInfo: {},
				recentMoments: [],
				totalMoments: 0,
				totalDays: 0,
				recentDays: 0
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
				
				// 加载最近记录
				this.loadRecentMoments()
				
				// 计算统计信息
				this.calculateStats()
			},
			
			loadRecentMoments() {
				const allMoments = uni.getStorageSync('babyMoments') || []
				this.recentMoments = allMoments.slice(0, 6) // 显示最近6条
			},
			
			calculateStats() {
				const allMoments = uni.getStorageSync('babyMoments') || []
				this.totalMoments = allMoments.length
				
				if (this.babyInfo.birthDate) {
					const birthDate = new Date(this.babyInfo.birthDate)
					const now = new Date()
					this.totalDays = Math.floor((now - birthDate) / (1000 * 60 * 60 * 24))
				}
				
				// 计算最近7天内的记录数
				const sevenDaysAgo = new Date()
				sevenDaysAgo.setDate(sevenDaysAgo.getDate() - 7)
				this.recentDays = allMoments.filter(moment => 
					new Date(moment.date) >= sevenDaysAgo
				).length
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
			
			goToMoments() {
				uni.switchTab({
					url: '/pages/moments/moments'
				})
			},
			
			goToTimeline() {
				uni.switchTab({
					url: '/pages/timeline/timeline'
				})
			},
			
			goToSettings() {
				uni.switchTab({
					url: '/pages/settings/settings'
				})
			},
			
			viewMoment(moment) {
				// 可以跳转到详情页面
				console.log('查看记录:', moment)
			}
		}
	}
</script>

<style scoped>
	.welcome-card {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		border-radius: 20rpx;
		padding: 40rpx;
		margin-bottom: 30rpx;
		color: white;
	}
	
	.baby-info {
		display: flex;
		align-items: center;
	}
	
	.baby-avatar {
		width: 120rpx;
		height: 120rpx;
		border-radius: 60rpx;
		margin-right: 30rpx;
		border: 4rpx solid rgba(255, 255, 255, 0.3);
	}
	
	.baby-details {
		flex: 1;
	}
	
	.baby-name {
		font-size: 40rpx;
		font-weight: bold;
		display: block;
		margin-bottom: 10rpx;
	}
	
	.baby-age {
		font-size: 28rpx;
		opacity: 0.9;
	}
	
	.no-baby-info {
		text-align: center;
	}
	
	.welcome-text {
		font-size: 36rpx;
		font-weight: bold;
		display: block;
		margin-bottom: 10rpx;
	}
	
	.sub-text {
		font-size: 28rpx;
		opacity: 0.9;
	}
	
	.quick-actions {
		display: flex;
		justify-content: space-around;
		margin-bottom: 40rpx;
	}
	
	.action-item {
		display: flex;
		flex-direction: column;
		align-items: center;
		padding: 30rpx;
		background: white;
		border-radius: 16rpx;
		box-shadow: 0 4rpx 12rpx rgba(0, 0, 0, 0.1);
		flex: 1;
		margin: 0 10rpx;
	}
	
	.action-icon {
		font-size: 60rpx;
		margin-bottom: 15rpx;
	}
	
	.action-text {
		font-size: 28rpx;
		color: #333;
	}
	
	.section-title {
		font-size: 32rpx;
		font-weight: bold;
		color: #333;
		margin-bottom: 20rpx;
	}
	
	.moments-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 20rpx;
	}
	
	.moment-item {
		background: white;
		border-radius: 12rpx;
		overflow: hidden;
		box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.1);
	}
	
	.moment-thumbnail {
		width: 100%;
		height: 200rpx;
	}
	
	.moment-info {
		padding: 15rpx;
	}
	
	.moment-date {
		font-size: 24rpx;
		color: #666;
		display: block;
		margin-bottom: 5rpx;
	}
	
	.moment-mood {
		font-size: 26rpx;
		color: #333;
	}
	
	.stats-section {
		margin-top: 40rpx;
	}
	
	.stats-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 20rpx;
	}
	
	.stat-item {
		background: white;
		border-radius: 16rpx;
		padding: 30rpx 20rpx;
		text-align: center;
		box-shadow: 0 2rpx 8rpx rgba(0, 0, 0, 0.1);
	}
	
	.stat-number {
		font-size: 48rpx;
		font-weight: bold;
		color: #667eea;
		display: block;
		margin-bottom: 10rpx;
	}
	
	.stat-label {
		font-size: 24rpx;
		color: #666;
	}
</style>