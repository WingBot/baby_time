<template>
	<view class="container">
		<!-- 添加按钮 -->
		<view class="add-button" @click="showAddModal">
			<text class="add-icon">+</text>
			<text class="add-text">记录新时刻</text>
		</view>
		
		<!-- 记录列表 -->
		<view class="moments-list">
			<view 
				class="moment-card" 
				v-for="(moment, index) in momentsList" 
				:key="index"
				@click="viewMomentDetail(moment)"
			>
				<view class="moment-header">
					<text class="moment-date">{{ formatDate(moment.date) }}</text>
					<text class="moment-mood">{{ moment.mood }}</text>
				</view>
				
				<view class="moment-content">
					<view class="media-section">
						<image 
							v-if="moment.mediaType === 'image'" 
							:src="moment.mediaUrl" 
							class="moment-image"
							mode="aspectFill"
						/>
						<video 
							v-else-if="moment.mediaType === 'video'" 
							:src="moment.mediaUrl" 
							class="moment-video"
							controls
						/>
					</view>
					
					<view class="diary-section" v-if="moment.diary">
						<text class="diary-text">{{ moment.diary }}</text>
					</view>
				</view>
				
				<view class="moment-footer">
					<text class="moment-time">{{ formatTime(moment.date) }}</text>
					<view class="moment-actions">
						<text class="action-btn" @click.stop="editMoment(moment, index)">编辑</text>
						<text class="action-btn delete" @click.stop="deleteMoment(index)">删除</text>
					</view>
				</view>
			</view>
		</view>
		
		<!-- 空状态 -->
		<view class="empty-state" v-if="momentsList.length === 0">
			<text class="empty-icon">📷</text>
			<text class="empty-text">还没有记录任何时刻</text>
			<text class="empty-subtext">点击上方按钮开始记录宝宝的美好时光</text>
		</view>
		
		<!-- 添加/编辑模态框 -->
		<view class="modal-overlay" v-if="showModal" @click="hideModal">
			<view class="modal-content" @click.stop>
				<view class="modal-header">
					<text class="modal-title">{{ isEditing ? '编辑记录' : '添加新记录' }}</text>
					<text class="modal-close" @click="hideModal">×</text>
				</view>
				
				<view class="modal-body">
					<!-- 日期选择 -->
					<view class="form-group">
						<text class="form-label">日期</text>
						<picker 
							mode="date" 
							:value="momentForm.date" 
							@change="onDateChange"
						>
							<view class="picker-input">
								{{ momentForm.date || '请选择日期' }}
							</view>
						</picker>
					</view>
					
					<!-- 心情选择 -->
					<view class="form-group">
						<text class="form-label">心情</text>
						<picker 
							mode="selector" 
							:range="moodOptions" 
							:value="momentForm.moodIndex" 
							@change="onMoodChange"
						>
							<view class="picker-input">
								{{ moodOptions[momentForm.moodIndex] || '请选择心情' }}
							</view>
						</picker>
					</view>
					
					<!-- 媒体上传 -->
					<view class="form-group">
						<text class="form-label">照片/视频</text>
						<view class="media-upload">
							<view class="upload-buttons">
								<button class="upload-btn" @click="chooseImage">选择照片</button>
								<button class="upload-btn" @click="chooseVideo">选择视频</button>
							</view>
							<view class="media-preview" v-if="momentForm.mediaUrl">
								<image 
									v-if="momentForm.mediaType === 'image'" 
									:src="momentForm.mediaUrl" 
									class="preview-image"
									mode="aspectFill"
								/>
								<video 
									v-else-if="momentForm.mediaType === 'video'" 
									:src="momentForm.mediaUrl" 
									class="preview-video"
									controls
								/>
								<text class="remove-media" @click="removeMedia">删除</text>
							</view>
						</view>
					</view>
					
					<!-- 日记输入 -->
					<view class="form-group">
						<text class="form-label">心情日记</text>
						<textarea 
							v-model="momentForm.diary" 
							class="diary-input"
							placeholder="记录这一刻的心情和感受..."
							maxlength="500"
						/>
						<text class="char-count">{{ momentForm.diary.length }}/500</text>
					</view>
				</view>
				
				<view class="modal-footer">
					<button class="btn-secondary" @click="hideModal">取消</button>
					<button class="btn-primary" @click="saveMoment">保存</button>
				</view>
			</view>
		</view>
	</view>
</template>

<script>
	export default {
		data() {
			return {
				momentsList: [],
				showModal: false,
				isEditing: false,
				editingIndex: -1,
				momentForm: {
					date: '',
					moodIndex: 0,
					mediaType: '',
					mediaUrl: '',
					diary: ''
				},
				moodOptions: ['😊 开心', '😍 兴奋', '😴 困倦', '😢 哭闹', '🤔 好奇', '😋 满足', '😤 生气', '😌 安静']
			}
		},
		onLoad() {
			this.loadMoments()
		},
		onShow() {
			this.loadMoments()
		},
		methods: {
			loadMoments() {
				const moments = uni.getStorageSync('babyMoments') || []
				this.momentsList = moments.sort((a, b) => new Date(b.date) - new Date(a.date))
			},
			
			showAddModal() {
				this.isEditing = false
				this.editingIndex = -1
				this.resetForm()
				this.showModal = true
			},
			
			hideModal() {
				this.showModal = false
				this.resetForm()
			},
			
			resetForm() {
				this.momentForm = {
					date: this.formatDateForPicker(new Date()),
					moodIndex: 0,
					mediaType: '',
					mediaUrl: '',
					diary: ''
				}
			},
			
			formatDateForPicker(date) {
				const year = date.getFullYear()
				const month = String(date.getMonth() + 1).padStart(2, '0')
				const day = String(date.getDate()).padStart(2, '0')
				return `${year}-${month}-${day}`
			},
			
			onDateChange(e) {
				this.momentForm.date = e.detail.value
			},
			
			onMoodChange(e) {
				this.momentForm.moodIndex = e.detail.value
			},
			
			chooseImage() {
				uni.chooseImage({
					count: 1,
					sizeType: ['compressed'],
					sourceType: ['album', 'camera'],
					success: (res) => {
						this.momentForm.mediaType = 'image'
						this.momentForm.mediaUrl = res.tempFilePaths[0]
					}
				})
			},
			
			chooseVideo() {
				uni.chooseVideo({
					sourceType: ['album', 'camera'],
					maxDuration: 60,
					camera: 'back',
					success: (res) => {
						this.momentForm.mediaType = 'video'
						this.momentForm.mediaUrl = res.tempFilePath
					}
				})
			},
			
			removeMedia() {
				this.momentForm.mediaType = ''
				this.momentForm.mediaUrl = ''
			},
			
			saveMoment() {
				if (!this.momentForm.date) {
					uni.showToast({
						title: '请选择日期',
						icon: 'none'
					})
					return
				}
				
				if (!this.momentForm.mediaUrl) {
					uni.showToast({
						title: '请上传照片或视频',
						icon: 'none'
					})
					return
				}
				
				const moment = {
					id: this.isEditing ? this.momentsList[this.editingIndex].id : Date.now(),
					date: this.momentForm.date,
					mood: this.moodOptions[this.momentForm.moodIndex],
					mediaType: this.momentForm.mediaType,
					mediaUrl: this.momentForm.mediaUrl,
					diary: this.momentForm.diary,
					createTime: new Date().toISOString()
				}
				
				if (this.isEditing) {
					this.momentsList[this.editingIndex] = moment
				} else {
					this.momentsList.unshift(moment)
				}
				
				uni.setStorageSync('babyMoments', this.momentsList)
				
				uni.showToast({
					title: this.isEditing ? '更新成功' : '保存成功',
					icon: 'success'
				})
				
				this.hideModal()
			},
			
			editMoment(moment, index) {
				this.isEditing = true
				this.editingIndex = index
				this.momentForm = {
					date: moment.date,
					moodIndex: this.moodOptions.findIndex(mood => mood === moment.mood),
					mediaType: moment.mediaType,
					mediaUrl: moment.mediaUrl,
					diary: moment.diary || ''
				}
				this.showModal = true
			},
			
			deleteMoment(index) {
				uni.showModal({
					title: '确认删除',
					content: '确定要删除这条记录吗？',
					success: (res) => {
						if (res.confirm) {
							this.momentsList.splice(index, 1)
							uni.setStorageSync('babyMoments', this.momentsList)
							uni.showToast({
								title: '删除成功',
								icon: 'success'
							})
						}
					}
				})
			},
			
			viewMomentDetail(moment) {
				// 可以跳转到详情页面
				console.log('查看详情:', moment)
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
			}
		}
	}
</script>

<style scoped>
	.add-button {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		color: white;
		border-radius: 50rpx;
		padding: 25rpx 40rpx;
		margin-bottom: 30rpx;
		display: flex;
		align-items: center;
		justify-content: center;
		box-shadow: 0 4rpx 12rpx rgba(102, 126, 234, 0.3);
	}
	
	.add-icon {
		font-size: 40rpx;
		margin-right: 15rpx;
	}
	
	.add-text {
		font-size: 32rpx;
		font-weight: bold;
	}
	
	.moments-list {
		margin-bottom: 40rpx;
	}
	
	.moment-card {
		background: white;
		border-radius: 16rpx;
		margin-bottom: 20rpx;
		overflow: hidden;
		box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.1);
	}
	
	.moment-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 20rpx 30rpx;
		border-bottom: 1rpx solid #f0f0f0;
	}
	
	.moment-date {
		font-size: 32rpx;
		font-weight: bold;
		color: #333;
	}
	
	.moment-mood {
		font-size: 28rpx;
		color: #666;
	}
	
	.moment-content {
		padding: 20rpx 30rpx;
	}
	
	.media-section {
		margin-bottom: 20rpx;
	}
	
	.moment-image {
		width: 100%;
		max-height: 400rpx;
		border-radius: 12rpx;
	}
	
	.moment-video {
		width: 100%;
		max-height: 400rpx;
		border-radius: 12rpx;
	}
	
	.diary-section {
		background: #f8f9fa;
		border-radius: 12rpx;
		padding: 20rpx;
	}
	
	.diary-text {
		font-size: 28rpx;
		color: #333;
		line-height: 1.6;
	}
	
	.moment-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 15rpx 30rpx;
		background: #f8f9fa;
	}
	
	.moment-time {
		font-size: 24rpx;
		color: #999;
	}
	
	.moment-actions {
		display: flex;
		gap: 20rpx;
	}
	
	.action-btn {
		font-size: 24rpx;
		color: #667eea;
		padding: 5rpx 10rpx;
	}
	
	.action-btn.delete {
		color: #ff6b6b;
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
	
	.modal-overlay {
		position: fixed;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		background: rgba(0, 0, 0, 0.5);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
	}
	
	.modal-content {
		background: white;
		border-radius: 20rpx;
		width: 90%;
		max-height: 80%;
		overflow: hidden;
	}
	
	.modal-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 30rpx;
		border-bottom: 1rpx solid #f0f0f0;
	}
	
	.modal-title {
		font-size: 32rpx;
		font-weight: bold;
		color: #333;
	}
	
	.modal-close {
		font-size: 40rpx;
		color: #999;
	}
	
	.modal-body {
		padding: 30rpx;
		max-height: 60vh;
		overflow-y: auto;
	}
	
	.form-group {
		margin-bottom: 30rpx;
	}
	
	.form-label {
		font-size: 28rpx;
		color: #333;
		display: block;
		margin-bottom: 15rpx;
	}
	
	.picker-input {
		background: #f8f8f8;
		border-radius: 12rpx;
		padding: 20rpx;
		font-size: 30rpx;
		color: #333;
		border: 2rpx solid #e0e0e0;
	}
	
	.media-upload {
		border: 2rpx dashed #ccc;
		border-radius: 12rpx;
		padding: 20rpx;
	}
	
	.upload-buttons {
		display: flex;
		gap: 20rpx;
		margin-bottom: 20rpx;
	}
	
	.upload-btn {
		flex: 1;
		background: #f0f0f0;
		color: #333;
		border-radius: 8rpx;
		padding: 15rpx;
		font-size: 26rpx;
		border: none;
	}
	
	.media-preview {
		position: relative;
	}
	
	.preview-image {
		width: 100%;
		max-height: 300rpx;
		border-radius: 8rpx;
	}
	
	.preview-video {
		width: 100%;
		max-height: 300rpx;
		border-radius: 8rpx;
	}
	
	.remove-media {
		position: absolute;
		top: 10rpx;
		right: 10rpx;
		background: rgba(0, 0, 0, 0.6);
		color: white;
		padding: 10rpx 15rpx;
		border-radius: 20rpx;
		font-size: 24rpx;
	}
	
	.diary-input {
		width: 100%;
		min-height: 200rpx;
		background: #f8f8f8;
		border-radius: 12rpx;
		padding: 20rpx;
		font-size: 28rpx;
		border: 2rpx solid #e0e0e0;
		box-sizing: border-box;
	}
	
	.char-count {
		font-size: 24rpx;
		color: #999;
		text-align: right;
		margin-top: 10rpx;
	}
	
	.modal-footer {
		display: flex;
		gap: 20rpx;
		padding: 30rpx;
		border-top: 1rpx solid #f0f0f0;
	}
	
	.modal-footer button {
		flex: 1;
		padding: 20rpx;
		border-radius: 12rpx;
		font-size: 30rpx;
		border: none;
	}
	
	.btn-secondary {
		background: #f0f0f0;
		color: #333;
	}
	
	.btn-primary {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		color: white;
	}
</style>