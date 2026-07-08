WangLihongCmd = class("WangLihongCmd", LuaCommandBase)

-- 1、获取吟游诗人的相关信息
-- 命令：
-- minstrel.info
-- c -> s

-- s -> c
-- {
-- info：{
-- 		listen:int,今日已试听次数
-- 		listentime：long，今日第一次试听时间
-- 		listen_total_times:int,今日可试听总次数
		
-- 		share:int,今日已分享次数
-- 		sharetime：long，今日第一次分享时间
-- 		share_total_times：int，今日可分享总次数
		
-- 		reward:int,今日已领取奖励次数（点击NPC)
-- 		rewardtime:long，今日最后一次领奖时间	
-- 		interval：领奖间隔时间（秒）
-- 		initdelay：第一次领奖时间（秒）
-- 		reward_total_times：每日可领奖次数
-- 	}
-- }
function WangLihongCmd:ctor(  )
	self.super.ctor(self, "minstrel.info")
end

function WangLihongCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "minstrel.info" then
		return false
	end
	MyPrint("WangLihongCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("WangLihongCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	require "game.controller.LuaActivityController"
	LuaActivityController.getInstance():onGetWangLihongData(params)
	return true
end






-- 2、试听
-- 命令：
-- minstrel.listen
-- c -> s
-- {	
-- }
-- s -> c
-- {	
-- 	info：{
-- 		listen:int,今日已试听次数
-- 		listentime：long，今日第一次试听时间
-- 		listen_total_times:int,今日可试听总次数
		
-- 		share:int,今日已分享次数
-- 		sharetime：long，今日第一次分享时间
-- 		share_total_times：int，今日可分享总次数
		
-- 		reward:int,今日已领取奖励次数（点击NPC)
-- 		rewardtime:long，今日最后一次领奖时间	
-- 		interval：领奖间隔时间（秒）
-- 		initdelay：第一次领奖时间（秒）
-- 		reward_total_times：每日可领奖次数
-- 	}
-- 	rewards：[],本次领取的奖励数组（如果有）
-- }

WangLihongListenCmd = class("WangLihongListenCmd", LuaCommandBase)

function WangLihongListenCmd:ctor(  )
	self.super.ctor(self, "minstrel.listen")
end

function WangLihongListenCmd:handleReceive( dict )
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "minstrel.listen" then
		return false
	end
	MyPrint("WangLihongListenCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("WangLihongListenCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	require "game.controller.LuaActivityController"
	LuaActivityController.getInstance():onShitingWangLihong(params)
	return true
end






-- 3、分享
-- 命令：
-- minstrel.share
-- c -> s
-- {	
-- }
-- s -> c
-- {	
-- 	info：{
-- 		listen:int,今日已试听次数
-- 		listentime：long，今日第一次试听时间
-- 		listen_total_times:int,今日可试听总次数
		
-- 		share:int,今日已分享次数
-- 		sharetime：long，今日第一次分享时间
-- 		share_total_times：int，今日可分享总次数
		
-- 		reward:int,今日已领取奖励次数（点击NPC)
-- 		rewardtime:long，今日最后一次领奖时间	
-- 		interval：领奖间隔时间（秒）
-- 		initdelay：第一次领奖时间（秒）
-- 		reward_total_times：每日可领奖次数
-- 	}
-- 	rewards：[],本次领取的奖励数组（如果有）
-- }

WangLihongShareCmd = class("WangLihongShareCmd", LuaCommandBase)

function WangLihongShareCmd:ctor(  )
	self.super.ctor(self, "minstrel.share")
end

function WangLihongShareCmd:handleReceive( dict )
	if nil == dict then
		return false
	end
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "minstrel.share" then
		return false
	end
	MyPrint("WangLihongShareCmd:handleReceive")
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("WangLihongShareCmd:handleReceive ... errorCode .. " .. errorCode)
		return true
	end

	require "game.controller.LuaActivityController"
	LuaActivityController.getInstance():onFenxiangWangLihong(params)
	return true
end

