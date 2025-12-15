<template>
	<view id="app">
		<view class="app-container">
			<!-- 应用内容 -->
		</view>
	</view>
</template>

<script>
	import { initDemoData } from '@/utils/initData.js'
	
	export default {
		onLaunch: function() {
			console.log('App Launch')
			// 初始化演示数据
			initDemoData()
		},
		onShow: function() {
			console.log('App Show')
		},
		onHide: function() {
			console.log('App Hide')
		}
	}
</script>

<style>
	/*每个页面公共css */
	.app-container {
		min-height: 100vh;
		background-color: #f8f8f8;
	}
	
	/* 通用样式 */
	.container {
		padding: 20rpx;
	}
	
	.card {
		background: white;
		border-radius: 16rpx;
		padding: 30rpx;
		margin-bottom: 20rpx;
		box-shadow: 0 2rpx 12rpx rgba(0, 0, 0, 0.1);
	}
	
	.btn-primary {
		background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
		color: white;
		border-radius: 50rpx;
		padding: 20rpx 40rpx;
		font-size: 32rpx;
		border: none;
	}
	
	.btn-secondary {
		background: #f0f0f0;
		color: #333;
		border-radius: 50rpx;
		padding: 20rpx 40rpx;
		font-size: 32rpx;
		border: none;
	}
	
	.input-field {
		background: #f8f8f8;
		border-radius: 12rpx;
		padding: 20rpx;
		font-size: 30rpx;
		border: 2rpx solid #e0e0e0;
		margin-bottom: 20rpx;
	}
	
	.input-field:focus {
		border-color: #667eea;
	}
	
	.title {
		font-size: 36rpx;
		font-weight: bold;
		color: #333;
		margin-bottom: 20rpx;
	}
	
	.subtitle {
		font-size: 28rpx;
		color: #666;
		margin-bottom: 15rpx;
	}
</style>