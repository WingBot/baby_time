<template>
	<view class="container">
		<view class="card">
			<view class="title">群晖 WebDAV 配置</view>
			
			<view class="subtitle">服务器地址</view>
			<input 
				class="input-field" 
				v-model="webdavConfig.serverUrl" 
				placeholder="请输入群晖 WebDAV 服务器地址"
				type="text"
			/>
			
			<view class="subtitle">用户名</view>
			<input 
				class="input-field" 
				v-model="webdavConfig.username" 
				placeholder="请输入用户名"
				type="text"
			/>
			
			<view class="subtitle">密码</view>
			<input 
				class="input-field" 
				v-model="webdavConfig.password" 
				placeholder="请输入密码"
				type="password"
			/>
			
			<view class="subtitle">上传目录</view>
			<input 
				class="input-field" 
				v-model="webdavConfig.uploadPath" 
				placeholder="请输入上传目录路径"
				type="text"
			/>
			
			<button class="btn-primary" @click="testConnection">测试连接</button>
		</view>
		
		<view class="card">
			<view class="title">宝宝信息</view>
			
			<view class="subtitle">宝宝姓名</view>
			<input 
				class="input-field" 
				v-model="babyInfo.name" 
				placeholder="请输入宝宝姓名"
				type="text"
			/>
			
			<view class="subtitle">出生日期</view>
			<picker 
				mode="date" 
				:value="babyInfo.birthDate" 
				@change="onBirthDateChange"
			>
				<view class="input-field picker-input">
					{{ babyInfo.birthDate || '请选择出生日期' }}
				</view>
			</picker>
			
			<view class="subtitle">性别</view>
			<picker 
				mode="selector" 
				:range="genderOptions" 
				:value="babyInfo.genderIndex" 
				@change="onGenderChange"
			>
				<view class="input-field picker-input">
					{{ genderOptions[babyInfo.genderIndex] || '请选择性别' }}
				</view>
			</picker>
			
			<view class="subtitle">宝宝照片</view>
			<view class="photo-upload" @click="chooseBabyPhoto">
				<image 
					v-if="babyInfo.photo" 
					:src="babyInfo.photo" 
					class="baby-photo"
					mode="aspectFill"
				/>
				<view v-else class="photo-placeholder">
					<text>点击上传宝宝照片</text>
				</view>
			</view>
		</view>
		
		<view class="card">
			<view class="title">其他设置</view>
			
			<view class="setting-item">
				<text class="setting-label">自动备份到云端</text>
				<switch 
					:checked="settings.autoBackup" 
					@change="onAutoBackupChange"
					color="#667eea"
				/>
			</view>
			
			<view class="setting-item">
				<text class="setting-label">提醒记录</text>
				<switch 
					:checked="settings.reminder" 
					@change="onReminderChange"
					color="#667eea"
				/>
			</view>
			
			<view class="subtitle">提醒时间</view>
			<picker 
				mode="time" 
				:value="settings.reminderTime" 
				@change="onReminderTimeChange"
			>
				<view class="input-field picker-input">
					{{ settings.reminderTime || '请选择提醒时间' }}
				</view>
			</picker>
		</view>
		
		<button class="btn-primary save-btn" @click="saveSettings">保存设置</button>
	</view>
</template>

<script>
	export default {
		data() {
			return {
				webdavConfig: {
					serverUrl: '',
					username: '',
					password: '',
					uploadPath: '/baby-photos'
				},
				babyInfo: {
					name: '',
					birthDate: '',
					genderIndex: 0,
					photo: ''
				},
				settings: {
					autoBackup: true,
					reminder: false,
					reminderTime: ''
				},
				genderOptions: ['男', '女']
			}
		},
		onLoad() {
			this.loadSettings()
		},
		methods: {
			// 测试 WebDAV 连接
			async testConnection() {
				if (!this.webdavConfig.serverUrl || !this.webdavConfig.username || !this.webdavConfig.password) {
					uni.showToast({
						title: '请填写完整的连接信息',
						icon: 'none'
					})
					return
				}
				
				uni.showLoading({
					title: '测试连接中...'
				})
				
				try {
					// 这里应该实现实际的 WebDAV 连接测试
					// 模拟测试
					await new Promise(resolve => setTimeout(resolve, 2000))
					
					uni.hideLoading()
					uni.showToast({
						title: '连接成功！',
						icon: 'success'
					})
				} catch (error) {
					uni.hideLoading()
					uni.showToast({
						title: '连接失败，请检查配置',
						icon: 'none'
					})
				}
			},
			
			// 选择宝宝照片
			chooseBabyPhoto() {
				uni.chooseImage({
					count: 1,
					sizeType: ['compressed'],
					sourceType: ['album', 'camera'],
					success: (res) => {
						this.babyInfo.photo = res.tempFilePaths[0]
					}
				})
			},
			
			// 出生日期变化
			onBirthDateChange(e) {
				this.babyInfo.birthDate = e.detail.value
			},
			
			// 性别变化
			onGenderChange(e) {
				this.babyInfo.genderIndex = e.detail.value
			},
			
			// 自动备份开关
			onAutoBackupChange(e) {
				this.settings.autoBackup = e.detail.value
			},
			
			// 提醒开关
			onReminderChange(e) {
				this.settings.reminder = e.detail.value
			},
			
			// 提醒时间变化
			onReminderTimeChange(e) {
				this.settings.reminderTime = e.detail.value
			},
			
			// 保存设置
			saveSettings() {
				const allSettings = {
					webdavConfig: this.webdavConfig,
					babyInfo: this.babyInfo,
					settings: this.settings
				}
				
				uni.setStorageSync('babyTimeSettings', allSettings)
				
				uni.showToast({
					title: '设置保存成功！',
					icon: 'success'
				})
			},
			
			// 加载设置
			loadSettings() {
				const savedSettings = uni.getStorageSync('babyTimeSettings')
				if (savedSettings) {
					this.webdavConfig = { ...this.webdavConfig, ...savedSettings.webdavConfig }
					this.babyInfo = { ...this.babyInfo, ...savedSettings.babyInfo }
					this.settings = { ...this.settings, ...savedSettings.settings }
				}
			}
		}
	}
</script>

<style scoped>
	.picker-input {
		display: flex;
		align-items: center;
		color: #333;
	}
	
	.photo-upload {
		width: 200rpx;
		height: 200rpx;
		border: 2rpx dashed #ccc;
		border-radius: 12rpx;
		display: flex;
		align-items: center;
		justify-content: center;
		margin-bottom: 20rpx;
	}
	
	.baby-photo {
		width: 100%;
		height: 100%;
		border-radius: 10rpx;
	}
	
	.photo-placeholder {
		text-align: center;
		color: #999;
		font-size: 24rpx;
	}
	
	.setting-item {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 20rpx 0;
		border-bottom: 1rpx solid #f0f0f0;
	}
	
	.setting-label {
		font-size: 30rpx;
		color: #333;
	}
	
	.save-btn {
		width: 100%;
		margin-top: 40rpx;
	}
	
	.card {
		background: white;
		border-radius: 16rpx;
		padding: 30rpx;
		margin-bottom: 20rpx;
		box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.1);
	}
	
	.title {
		font-size: 36rpx;
		font-weight: bold;
		color: #333;
		margin-bottom: 30rpx;
	}
	
	.subtitle {
		font-size: 28rpx;
		color: #666;
		margin-bottom: 15rpx;
		margin-top: 20rpx;
	}
	
	.input-field {
		background: #f8f8f8;
		border-radius: 12rpx;
		padding: 20rpx;
		font-size: 30rpx;
		border: 2rpx solid #e0e0e0;
		margin-bottom: 20rpx;
		width: 100%;
		box-sizing: border-box;
	}
	
	.btn-primary {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		color: white;
		border-radius: 50rpx;
		padding: 20rpx 40rpx;
		font-size: 32rpx;
		border: none;
	}
</style>