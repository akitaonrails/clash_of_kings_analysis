-- @Author: yanwei
-- @Date:   2020-06-23 14:26:56
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-28 18:29:07
-- 阵法拍卖行相关的协议
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTCommandBase = Drequire('game.formationTrain.models.BaseCommand')
local FTAuctionCmd = class('FTAuctionCmd')
function FTAuctionCmd:create(  )
	local cmdManager = FTAuctionCmd.new()
	cmdManager:init()
	return cmdManager
end

function FTAuctionCmd:init(  )

end

local FTAuctionTestCmd = class('FTAuctionTestCmd', FTCommandBase)
function FTAuctionTestCmd.create(  )
	local cmd = FTAuctionTestCmd.new()
	cmd:initWithName("formationTrain.bag")
	cmd:send() 
end

function FTAuctionTestCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
end

--[[
ftAuction.auctionAll 竞购列表
	参数
	1. 添加 handleID 1：阵法球 2：天使羽毛
	(int) flush 不下发或者为0时：不刷新  1:刷新  2:非付费玩的免费刷新 3:非付费玩家根据竞拍价免费刷新(本次新加逻辑)
    (long) price 玩家设置的扫货价格
	返回
	unReaded:未读邮件个数
	position(String):'1;2' 1-8代表8个位置(没选不传)
	group(String):'1;2' 1-4代表步骑弓车(没选不传)
	quality(String):'2;3' 2-5代表绿蓝紫橙(没选不传)
	info(array) [
		uuid: 商品UUID
		ftObj: FTobj阵法球obj
		endTime 结束时间戳
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		collect 0取消收藏 1加入收藏
		userState 0未出价 1已出价 2出价被超过
	]
	free_times 免费玩家搜索的次数
]]
local AuctionAllCmd = class('AuctionAllCmd', FTCommandBase)
function AuctionAllCmd.create( flush, handleID, price )
	handleID = handleID or FormationTrainCtr.AuctionType.AuctionFTObj
	local cmd = AuctionAllCmd.new()
	cmd:initWithName('ftAuction.auctionAll')
	cmd:putParam('flush', CCInteger:create(flush))
	cmd:putParam('handleID', CCInteger:create(handleID))
	if price then
		cmd:putParam('price', CCInteger:create(price))
	end
	if flush == 1 then
		--强制刷新带上筛选条件
		local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
		local filterData = auctionModel:getFilterData()
		local position = filterData.position
		local group = filterData.group
		local quality = filterData.quality
		if position then
			cmd:putParam('position', CCString:create(position))
			filterData.position = position
		end
		if group then
			cmd:putParam('group', CCString:create(group))
			filterData.group = group
		end
		if quality then
			cmd:putParam('quality', CCString:create(quality))
			filterData.quality = quality
		end
	end
	cmd.flushType = flush
	cmd.handleID = handleID
	cmd:send()
end

function AuctionAllCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:parseAuctionAll(tbl)
	if self.flushType == 0 then
		auctionModel:resetFilterData()
	end

	gNotifierCenter:trigger(Events.FTAuctionAuctionAll, tbl)
	gNotifierCenter:trigger(Events.FormationTrainMailRedPoint)
end

function AuctionAllCmd:errorCallBack( tbl )
	-- 异常处理
	if tbl.errorCode == '6000099' then
		local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
		local auctionAllData = auctionModel:getAuctionAllData()
		auctionAllData.info = {}
		self:dealData(auctionAllData)
		return
	end
	LuaController:flyHint("", "", getLang(tbl.errorCode))
end

--[[
ftAuction.auctionAllRules 竞购列表筛选规则
	参数
	position(String):'1;2' 1-8代表8个位置
	group(String):'1;2' 1-4代表步骑弓车
	quality(String):'2;3' 2-5代表绿蓝紫橙
	返回新规则下的竞购列表
	info(array) [
		uuid: 商品UUID
		ftObj: FTobj阵法球obj
		endTime 结束时间戳
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		userState 0未出价 1已出价 2出价被超过
		collect 0取消收藏 1加入收藏
	]
]]
local AuctionAllRulesCmd = class('AuctionAllRulesCmd', FTCommandBase)
function AuctionAllRulesCmd.create( position, group, quality )
	local cmd = AuctionAllRulesCmd.new()
	cmd:initWithName('ftAuction.auctionAllRules')
	local filterData = {}--筛选条件，目前只是本地保存
	position = position or ''
	if position then
		cmd:putParam('position', CCString:create(position))
	end
	group = group or ''
	if group then
		cmd:putParam('group', CCString:create(group))
	end
	quality = quality or ''
	if quality then
		cmd:putParam('quality', CCString:create(quality))
	end
	filterData.position = position or ''
	filterData.group = group or ''
	filterData.quality = quality or ''

	cmd.filterData = filterData
	cmd:send()
end

function AuctionAllRulesCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:setFilterData(self.filterData)
	auctionModel:parseAuctionAll(tbl)
	gNotifierCenter:trigger(Events.FTAuctionAuctionAll, tbl)
end

function AuctionAllRulesCmd:errorCallBack( tbl )
	-- 异常处理
	if tbl.errorCode == '6000099' then
		local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
		local auctionAllData = auctionModel:getAuctionAllData()
		auctionAllData.info = {}
		self:dealData(auctionAllData)
		return
	end
	LuaController:flyHint("", "", getLang(tbl.errorCode))
end

--[[
ftAuction.collect 收藏物品
	参数
	uuid: 商品UUID
	state 0取消收藏 1加入收藏
	返回
	uuid
	state
]]
local CollectCmd = class('CollectCmd', FTCommandBase)
function CollectCmd.create( uuid, state )
	local cmd = CollectCmd.new()
	cmd:initWithName('ftAuction.collect')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('state', CCInteger:create(state))
	cmd:send()
end

function CollectCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealCollect(tbl)
	gNotifierCenter:trigger(Events.FTAuctionCollect, tbl)
end

--[[
ftAuction.priceRecord 出价记录
	参数
	uuid: 商品UUID
	返回
	info(array)[
		name 玩家名字
		price 出价金额
		time 出价时间
	]
]]
local PriceRecordCmd = class('PriceRecordCmd', FTCommandBase)
function PriceRecordCmd.create( uuid )
	local cmd = PriceRecordCmd.new()
	cmd:initWithName('ftAuction.priceRecord')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send()
end

function PriceRecordCmd:dealData( tbl )
	table.sort( tbl.info, function ( a,b )
		return tonumber(a.time)>tonumber(b.time)
	end )
	gNotifierCenter:trigger(Events.FTAuctionPriceRecord, tbl)
end

--[[
ftAuction.auction 竞购某个阵法
	参数
	uuid: 商品UUID
	price 价格
	curPrice 当前价格
	返回
	uuid: 商品UUID
	errorObj错误信息
]]
local AuctionCmd = class('AuctionCmd', FTCommandBase)
function AuctionCmd.create( uuid, price, curPrice )
	local cmd = AuctionCmd.new()
	cmd:initWithName('ftAuction.auction')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('price', CCInteger:create(price))
	cmd:putParam('curPrice', CCInteger:create(curPrice))
	cmd._ftPrice = price
	cmd._ftUuid = uuid
	cmd:send()
end

function AuctionCmd:dealData( tbl )
	tbl.price = self._ftPrice
	tbl.collect = 1
	tbl.userState = 1
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealAuction(tbl)
	gNotifierCenter:trigger(Events.FTAuctionAuction, tbl)
end

function AuctionCmd:errorCallBack( tbl )
	-- 异常处理
	LuaController:flyHint("", "", getLang(tbl.errorCode))
	local uuid = self._ftUuid
	--请求商品信息
	local cmd = FormationTrainCtr.getInstance():getAuctionCmd()
	cmd:reqRefreshItemCmd(uuid)
end

--[[
ftAuction.buy 一口价购买某个阵法
	参数
	uuid: 商品UUID
	price 价格
	curPrice 当前价格
	返回
	uuid: 商品UUID
	ftObj 完整版FTobj
	buySelf 是否购买自己竞拍过的商品
	errorObj 错误信息处理
]]
local BuyCmd = class('BuyCmd', FTCommandBase)
function BuyCmd.create( uuid, price, curPrice )
	local cmd = BuyCmd.new()
	cmd:initWithName('ftAuction.buy')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('price', CCInteger:create(price))
	cmd:putParam('curPrice', CCInteger:create(curPrice))
	cmd._ftUuid = uuid
	cmd:send()
end

function BuyCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealBuy(tbl)
	gNotifierCenter:trigger(Events.FTAuctionBuy, tbl)
end

function BuyCmd:errorCallBack( tbl )
	-- 异常处理
	LuaController:flyHint("", "", getLang(tbl.errorCode))
	local uuid = self._ftUuid
	--请求商品信息
	local cmd = FormationTrainCtr.getInstance():getAuctionCmd()
	cmd:reqRefreshItemCmd(uuid)
end

--[[
ftAuction.ownSell 我的出售列表
	参数
	无
	返回
	info(array)[已上架列表
		uuid: 商品UUID
		ftObj: FTobj阵法球obj
		auctionPrice 竞拍价格
		endTime 结束时间戳
	]
	unLock(int) 已解锁个数
	lock(int) 未解锁个数
	price 解锁的价格
]]
local OwnSellCmd = class('OwnSellCmd', FTCommandBase)
function OwnSellCmd.create(  )
	local cmd = OwnSellCmd.new()
	cmd:initWithName('ftAuction.ownSell')
	cmd:send()
end

function OwnSellCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:parseOwnSell(tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnSell, tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnSellRedPoint)
end

--[[
ftAuction.unlockSell 解锁上架列表的格子
	参数
	无
	返回
	unLock(int) 已解锁个数
	lock(int) 未解锁个数
	price 解锁的价格
]]
local UnlockSellCmd = class('UnlockSellCmd', FTCommandBase)
function UnlockSellCmd.create(  )
	local cmd = UnlockSellCmd.new()
	cmd:initWithName('ftAuction.unlockSell')
	cmd:send()
end

function UnlockSellCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealUnlockSell(tbl)
	gNotifierCenter:trigger(Events.FTAuctionUnlockSell, tbl)
end

--[[
ftAuction.off 下架
	参数
	uuid: 商品UUID
	offCost: 下架费用
	返回
	uuid: 商品UUID
	ftObj 阵法
	errorObj 错误信息处理
]]
local OffCmd = class('OffCmd', FTCommandBase)
function OffCmd.create(uuid, offCost)
	offCost = offCost or 0
	local cmd = OffCmd.new()
	cmd:initWithName('ftAuction.off')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:putParam('offCost', CCInteger:create(offCost))
	cmd._ftUuid = uuid
	cmd:send()
end

function OffCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealOff(tbl)
	gNotifierCenter:trigger(Events.FTAuctionOff, tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnSellRedPoint)
end

function OffCmd:errorCallBack( tbl )
	-- 异常处理
	LuaController:flyHint("", "", getLang(tbl.errorCode))
	local uuid = self._ftUuid
	--请求商品信息
	local cmd = FormationTrainCtr.getInstance():getAuctionCmd()
	cmd:reqRefreshItemCmd(uuid)
end

--[[
ftAuction.putOn 上架
	参数
	uuid: 阵法球UUID
	auctionPrice 竞拍价格
	buyPrice 一口价价格
	time 上架时间（小时）
	&& 同时存在  道具
	itemId: 
	num:
	返回
	info 上架商品的信息
	{
		uuid: 商品UUID
		ballUuid: 阵法球uuid
		ftObj: FTobj阵法球obj
		endTime 结束时间戳
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
	}
]]
local PutOnCmd = class('PutOnCmd', FTCommandBase)
function PutOnCmd.create(uuid, auctionPrice, buyPrice, time, num)
	local cmd = PutOnCmd.new()
	cmd:initWithName('ftAuction.putOn')
	if not num then
		cmd:putParam('uuid', CCString:create(uuid))
	else
		cmd:putParam('uuid', CCString:create(''))
		cmd:putParam('itemId', CCString:create(uuid))
		cmd:putParam('num', CCInteger:create(num))
	end
	cmd:putParam('auctionPrice', CCInteger:create(auctionPrice))
	cmd:putParam('buyPrice', CCInteger:create(buyPrice))
	time = tonumber(time)
	cmd:putParam('time', CCInteger:create(time))
	cmd:send()
end

function PutOnCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealPutOn(tbl)
	gNotifierCenter:trigger(Events.FTAuctionPutOn, tbl)
end

--[[
ftAuction.getPutOnInfo 获取上架商品信息
	参数
	basicId 阵法basicId
	&&
	itemID
	返回
	basicId 阵法basicId
	minAuctPrice当前最低竞拍价
	minBuyPrice当前最低一口价
]]
local GetPutOnInfo = class('GetPutOnInfo', FTCommandBase)
function GetPutOnInfo.create( basicId, auctionType )
	local AuctionType = FormationTrainCtr.AuctionType
	local cmd = GetPutOnInfo.new()
	cmd:initWithName('ftAuction.getPutOnInfo')
	if auctionType == AuctionType.AuctionFTObj then
		cmd:putParam('basicId', CCString:create(basicId))
	elseif auctionType == AuctionType.AuctionItem then
		cmd:putParam('itemID', CCString:create(basicId))
		cmd:putParam('basicId', CCString:create('0'))--不用
	end
	cmd:send()
end

function GetPutOnInfo:dealData( tbl )
	gNotifierCenter:trigger(Events.FTAuctionGetPutOnInfo, tbl)
end

--[[
ftAuction.ownSellRecord 我的贸易记录
	参数
	无
	返回
	info(array)[
		ftObj: FTobj阵法球obj
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		endTime 时间戳记录
		sellState 0未卖出 1已卖出
		earn 如果已卖出，卖了多少钱
	]
]]
local OwnSellRecord = class('OwnSellRecord', FTCommandBase)
function OwnSellRecord.create(  )
	local cmd = OwnSellRecord.new()
	cmd:initWithName('ftAuction.ownSellRecord')
	cmd:send()
end

function OwnSellRecord:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealRecordObj(tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnSellRecord, tbl)
end

--[[
ftAuction.ownAuction 我的竞标
	参数
	无
	返回
	info(array)[
		uuid: 商品UUID
		ftObj: FTobj阵法球obj
		userState 0未出价 1已出价 2出价被超过
		initPrice 初始价格
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		endTime 结束时间戳
		collect 0取消收藏 1加入收藏
	]
]]
local OwnAuction = class('OwnAuction', FTCommandBase)
function OwnAuction.create(  )
	local cmd = OwnAuction.new()
	cmd:initWithName('ftAuction.ownAuction')
	cmd:send()
end

function OwnAuction:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:parseOwnAuction(tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnAuction, tbl)
end

--[[
ftAuction.ownAuctionRecord 竞拍战绩
	参数
	无
	返回
	info(array)[
		ftObj: FTobj阵法球obj
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		endTime 时间戳记录
		auctionState 0已经被别人竞价获得 1已经被别人一口价拍下 2竞拍购得 3一口价购得
		repay 未拍下时返还的费用
	]
]]
local OwnAuctionRecord = class('OwnAuctionRecord', FTCommandBase)
function OwnAuctionRecord.create(  )
	local cmd = OwnAuctionRecord.new()
	cmd:initWithName('ftAuction.ownAuctionRecord')
	cmd:send()
end

function OwnAuctionRecord:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealRecordObj(tbl)
	gNotifierCenter:trigger(Events.FTAuctionOwnAuctionRecord, tbl)
end

--[[
ftAuction.refreshItem 刷新单个商品
	参数
	uuid: 商品UUID
	返回
	info{ 单个商品信息
		uuid: 商品UUID
		ftObj: FTobj阵法球obj
		userState 0未出价 1已出价 2出价被超过
		goodsState 0上架 1下架 
		auctionPrice 竞拍价格
		buyPrice 一口价价格(没有设置可以不发这个字段)
		endTime 结束时间戳
		collect 0取消收藏 1加入收藏
	}
]]
local RefreshItemCmd = class('RefreshItemCmd', FTCommandBase)
function RefreshItemCmd.create( uuid )
	local cmd = RefreshItemCmd.new()
	cmd:initWithName('ftAuction.refreshItem')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send()
end

function RefreshItemCmd:dealData( tbl )
	FormationTrainCtr.getInstance():dealAuctionErr(tbl)
end

--******邮件相关*****
--[[
ftAuction.mails邮件列表
	
]]
local MailsCmd = class('MailsCmd', FTCommandBase)
function MailsCmd.create( pageIndex )
	local cmd = MailsCmd.new()
	cmd:initWithName('ftAuction.mails')
	cmd:putParam('pageIndex', CCInteger:create(pageIndex))
	cmd.pageIndex = pageIndex
	cmd:send()
end
function MailsCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	tbl.pageIndex = self.pageIndex
	auctionModel:parseMails(tbl)
	gNotifierCenter:trigger(Events.FTAuctionMails, tbl)
end
--[[
ftAuction.mailRead读邮件

]]
local MailReadCmd = class('MailReadCmd', FTCommandBase)
function MailReadCmd.create( uuid )
	local cmd = MailReadCmd.new()
	cmd:initWithName('ftAuction.mailRead')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send()
end
function MailReadCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealMailRead(tbl)
	gNotifierCenter:trigger(Events.FTAuctionMailRead, tbl)
end
--[[
ftAuction.mailReward领取奖励

]]
local MailRewardCmd = class('MailRewardCmd', FTCommandBase)
function MailRewardCmd.create( uuid )
	local cmd = MailRewardCmd.new()
	cmd:initWithName('ftAuction.mailReward')
	cmd:putParam('uuid', CCString:create(uuid))
	cmd:send()
end
function MailRewardCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealMailReward(tbl)
	gNotifierCenter:trigger(Events.FTAuctionMailReward, tbl)

	-- LuaController:flyHint("", "", getLang('650487'))--650487=领取成功
end
--[[
ftAuction.mailAllReward一键领取

]]
local MailAllRewardCmd = class('MailAllRewardCmd', FTCommandBase)
function MailAllRewardCmd.create( uuids )
	local cmd = MailAllRewardCmd.new()
	cmd:initWithName('ftAuction.mailAllReward')
	cmd:putParam('uuids', CCString:create(uuids))
	cmd:send()
end
function MailAllRewardCmd:dealData( tbl )
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealMailAllReward(tbl)
	gNotifierCenter:trigger(Events.FTAuctionMailAllReward, tbl)

	LuaController:flyHint("", "", getLang('650487'))--650487=领取成功
end

--[[
	ftAuction.mailAllDelete
	一键删除邮件
命令:mailAllDelete
params:
    (String) uuids 要删除的邮件id，客户端不传时认为是一键删除，客户端传入时认为是删除指定邮件。多个id用;连接
return:
    (int) status 0:没有可删除的邮件，1:删除了相应的邮件
    (Array) info 一键删除成功后，下发第一页邮件给客户端，用来刷新页面
]]
local MailAllDeleteCmd = class('MailAllDeleteCmd', FTCommandBase)
function MailAllDeleteCmd.create(uuids)
	local cmd = MailAllDeleteCmd.new()
	cmd:initWithName('ftAuction.mailAllDelete')
	if uuids then
		cmd:putParam('uuids', CCString:create(uuids))
		cmd.uuids = uuids
	end
	cmd:send()
end
function MailAllDeleteCmd:dealData(tbl)
	local auctionModel = FormationTrainCtr:getInstance():getAuctionModel()
	tbl.uuids = self.uuids
	auctionModel:dealMailAllDelete(tbl)
	gNotifierCenter:trigger(Events.FTAuctionMailAllDelete, tbl)
end

--[[
	ftAuction.quickBuy 自动扫货
	param:
		(long) price
		(int) num
		(int) round 这一波扫货中，这次是第几次请求。
	return
    (int) status 扫货状态：status 0 不用扫了，没有了 1还可以继续
    ISFSArray ftObjs 扫到的阵法
]]
local QuickBuyCmd = class('QuickBuyCmd', FTCommandBase)
function QuickBuyCmd.create(price, num, round)
	num = num or 1
	local cmd = QuickBuyCmd.new()
	cmd:initWithName('ftAuction.quickBuy')
	cmd:putParam('price', CCInteger:create(price))
	cmd:putParam('num', CCInteger:create(num))
	cmd:putParam('round', CCInteger:create(round))
	cmd:send()
end
function QuickBuyCmd:dealData(tbl)
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealQuickBuy(tbl)
	gNotifierCenter:trigger(Events.FTAuctionQuickBuy, tbl)
end

--[[
cmd:ftAuction.quickAuction 自动竞拍
param:
    (long) price
    (int) num
    (int) round 这一波扫货中，这次是第几次请求。

COKException E000000

return
    (int) status 扫货状态：0:没扫到，1:扫到了
    ISFSArray ftObjs 扫到的阵法
        ISFSObject
]]

local QuickAuctionCmd = class('QuickAuctionCmd', FTCommandBase)
function QuickAuctionCmd.create(price, num, round)
	num = num or 1
	local cmd = QuickAuctionCmd.new()
	cmd:initWithName('ftAuction.quickAuction')
	cmd:putParam('price', CCInteger:create(price))
	cmd:putParam('num', CCInteger:create(num))
	cmd:putParam('round', CCInteger:create(round))

	cmd:send()
end
function QuickAuctionCmd:dealData(tbl)
	local auctionModel = FormationTrainCtr.getInstance():getAuctionModel()
	auctionModel:dealQuickAuction(tbl)
	gNotifierCenter:trigger(Events.FTAuctionQuickAuction, tbl)
end

--********************************请求协议*****************************************
function FTAuctionCmd:reqTestCmd( ... )
	local cmd = FTAuctionCmd.create()
end

function FTAuctionCmd:reqAuctionAllCmd( flush, handleID, price )
	local cmd = AuctionAllCmd.create(flush, handleID, price)
end

function FTAuctionCmd:reqAuctionAllRulesCmd( position, group, quality )
	AuctionAllRulesCmd.create(position, group, quality)
end

function FTAuctionCmd:reqCollectCmd( uuid, state )
	CollectCmd.create(uuid, state)
end

function FTAuctionCmd:reqPriceRecordCmd( uuid )
	PriceRecordCmd.create(uuid)
end

function FTAuctionCmd:reqAuctionCmd( uuid, price, curPrice )
	AuctionCmd.create(uuid, price, curPrice)
end

function FTAuctionCmd:reqBuyCmd( uuid, price, curPrice )
	BuyCmd.create(uuid, price, curPrice)
end

function FTAuctionCmd:reqOwnSellCmd(  )
	OwnSellCmd.create()
end

function FTAuctionCmd:reqUnlockSell(  )
	UnlockSellCmd.create()
end

function FTAuctionCmd:reqOff( uuid, offCost )
	OffCmd.create(uuid, offCost)
end

function FTAuctionCmd:reqPutOn( uuid, auctionPrice, buyPrice, time, num )
	PutOnCmd.create(uuid, auctionPrice, buyPrice, time, num)
end

function FTAuctionCmd:reqGetPutOnInfo( basicId, auctionType )
	GetPutOnInfo.create(basicId, auctionType)
end

function FTAuctionCmd:reqOwnSellRecord(  )
	OwnSellRecord.create()
end

function FTAuctionCmd:reqOwnAuctionCmd(  )
	OwnAuction.create()
end

function FTAuctionCmd:reqOwnAuctionRecord(  )
	OwnAuctionRecord.create()
end

function FTAuctionCmd:reqRefreshItemCmd( uuid )
	RefreshItemCmd.create(uuid)
end

function FTAuctionCmd:reqMails( pageIndex )
	MailsCmd.create(pageIndex)
end

function FTAuctionCmd:reqMailRead( uuid )
	MailReadCmd.create(uuid)
end

function FTAuctionCmd:reqMailReward( uuid )
	MailRewardCmd.create(uuid)
end

function FTAuctionCmd:reqMailAllReward( uuids )
	if uuids == '' then
		return
	end
	MailAllRewardCmd.create(uuids)
end

function FTAuctionCmd:reqMailAllDelete(uuids)
	MailAllDeleteCmd.create(uuids)
end

function FTAuctionCmd:reqQuickBuy(price, num, round)
	QuickBuyCmd.create(price, num, round)
end

function FTAuctionCmd:reqQuickAuction( price, num, round )
	QuickAuctionCmd.create(price, num, round)
end

return FTAuctionCmd