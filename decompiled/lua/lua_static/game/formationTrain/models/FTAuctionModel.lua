-- @Author: yanwei
-- @Date:   2020-06-23 14:24:55
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-12-28 14:21:03
-- 阵法拍卖行相关的数据

local BaseModel = Drequire('game.formationTrain.models.BaseModel')
local FTAuctionModel = class('FTAuctionModel', BaseModel)

function FTAuctionModel:init(  )
	local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
	self.control = FormationTrainCtr:getInstance()

	self._dataAuctionAll = {} --竞购列表
	self._dataOwnSell = {} --我的出售
	self._dataOwnAuction = {} --我的竞标

	self._dataMails = {} --我的邮件

	self._dataFilters = {} -- 筛选条件

	self._dataLocalOpIndex = nil --本地我的商品的操作数量
	self._keyLocalOpIndex = 'OwnSellLocalOpIndex'
end

function FTAuctionModel:parseAuctionAll( tbl )
	-- 竞购列表
	self._dataAuctionAll = tbl
	self._dataAuctionAll.info = self._dataAuctionAll.info or {}
	local bagModel = self.control:getBagModel()
	for i, info in ipairs(tbl.info) do
		local ftObj = info.ftObj
		bagModel:setBaseConfig(ftObj)
	end
end

function FTAuctionModel:getAuctionAllData(  )
	return self._dataAuctionAll
end

function FTAuctionModel:setFilterData( filterData )
	-- 设置筛选条件
	-- data = {
	-- 	position(String):'1;2' 1-8代表8个位置(没选不传)
	-- 	group(String):'1;2' 1-4代表步骑弓车(没选不传)
	-- 	quality(String):'2;3' 2-5代表绿蓝紫橙(没选不传)
	-- }
	self._dataFilters = filterData
end

function FTAuctionModel:getFilterData( ... )
	return self._dataFilters
end

function FTAuctionModel:resetFilterData(  )
	self._dataFilters = {}
end

function FTAuctionModel:convertFilterToStr( selects )
	-- 把筛选项转换为str
	local res = {}
	for k,v in pairs(selects) do
		local strValue = {}
		if not table.isNilOrEmpty(v) then
			local first = true
			for value, _ in pairs(v) do
				if not first then
					strValue[#strValue+1] = ';'
				end
				strValue[#strValue+1] = value
				first = false
			end
		end
		strValue = table.concat(strValue, '')
		if not string.isNilOrEmpty(strValue) then
			if k == 'combination' then
				k = 'group'
			end
			res[k] = strValue
		end
	end
	return res
end

function FTAuctionModel:convertFilterToSelects(  )
	-- 把筛选项转换为字典
	local data = self._dataFilters
	local res = {}
	for k,v in pairs(data) do
		if not string.isNilOrEmpty(v) then
			if k == 'group' then
				k = 'combination'
			end
			local values = string.split(v, ';')
			res[k] = {}
			for _,value in ipairs(values) do
				value = tonumber(value)
				res[k][value] = true
			end
		end
	end
	return res

end

function FTAuctionModel:dealCollect( tbl )
	-- 处理收藏消息
	local uuid = tbl.uuid
	local state = tbl.state
	local auctionTab = self.control:getAuctionTab()
	if auctionTab == 'TabAuction' then
		--刷新总的竞购列表
		local infos = self._dataAuctionAll.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == uuid then
					info.collect = state
					break
				end
			end
		end
	end
	
	if auctionTab == 'TabCollect' then
		--移除取消收藏的
		local infos = self._dataOwnAuction.info
		if tonumber(state) == 0 and infos then
			local temp = {}
			for i, info in ipairs(infos) do
				if info.uuid ~= uuid then
					table.insert(temp, info)
				end
			end
			self._dataOwnAuction.info = temp
		end
	end
end

function FTAuctionModel:dealAuction( tbl )
	-- 竞购某个商品
	local uuid = tbl.uuid
	local price = tbl.price
	local collect = tbl.collect
	local state = tbl.userState or '1'
	local auctionTab = self.control:getAuctionTab()
	if auctionTab == 'TabAuction' then
		--刷新总的竞购列表
		local infos = self._dataAuctionAll.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == uuid then
					info.collect = collect
					info.auctionPrice = price
					info.userState = state
					break
				end
			end
		end
	end
	if auctionTab == 'TabCollect' then
		--刷新我的收藏列表
		local infos = self._dataOwnAuction.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == uuid then
					info.collect = collect
					info.auctionPrice = price
					info.userState = state
					break
				end
			end
		end
	end
end

function FTAuctionModel:dealBuy( tbl )
	-- 一口价某个商品
	local uuid = tbl.uuid
	local auctionTab = self.control:getAuctionTab()
	if auctionTab == 'TabAuction' then
		--刷新总的竞购列表
		local infos = self._dataAuctionAll.info
		if infos then
			local temp = {}
			for i, info in ipairs(infos) do
				if info.uuid ~= uuid then
					table.insert(temp, info)
				end
			end
			self._dataAuctionAll.info = temp
		end
	end
	if auctionTab == 'TabCollect' then
		--刷新我的收藏列表
		local infos = self._dataOwnAuction.info
		if infos then
			local temp = {}
			for i, info in ipairs(infos) do
				if info.uuid ~= uuid then
					table.insert(temp, info)
				end
			end
			self._dataOwnAuction.info = temp
		end
	end
	--更新邮件红点
	local num = 1
	if tbl.buySelf and tbl.buySelf == '1' then
		--购买自己竞拍过的商品
		num = 2
	end
	self:addMailRedPoint(num)
	--背包加入 走邮件
	-- local bagModel = self.control:getBagModel()
	-- bagModel:dealAddFTObj(tbl.ftObj)
end

function FTAuctionModel:deleteItem( uuid )
	-- 从列表中删除商品
	local auctionTab = self.control:getAuctionTab()
	if auctionTab == 'TabAuction' then
		--刷新总的竞购列表
		local infos = self._dataAuctionAll.info
		if infos then
			local temp = {}
			for i, info in ipairs(infos) do
				if info.uuid ~= uuid then
					table.insert(temp, info)
				end
			end
			self._dataAuctionAll.info = temp
		end
	end
	if auctionTab == 'TabCollect' then
		--刷新我的收藏列表
		local infos = self._dataOwnAuction.info
		if infos then
			local temp = {}
			for i, info in ipairs(infos) do
				if info.uuid ~= uuid then
					table.insert(temp, info)
				end
			end
			self._dataOwnAuction.info = temp
		end
	end
end

function FTAuctionModel:refreshItem( tbl )
	-- 刷新列表中的某个商品
	local auctionTab = self.control:getAuctionTab()
	local bagModel = self.control:getBagModel()
	local objInfo = tbl.info
	bagModel:setBaseConfig(objInfo.ftObj)
	if auctionTab == 'TabAuction' then
		--刷新总的竞购列表
		local infos = self._dataAuctionAll.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == objInfo.uuid then
					infos[i] = objInfo
					break;
				end
			end
		end
	end

	if auctionTab == 'TabSell' then
		local infos = self._dataOwnSell.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == objInfo.uuid then
					info.auctionPrice = objInfo.auctionPrice --更新竞拍价格
					info.opIndex = objInfo.opIndex
					break;
				end
			end
		end
	end

	if auctionTab == 'TabCollect' then
		--刷新我的收藏列表
		local infos = self._dataOwnAuction.info
		if infos then
			for i, info in ipairs(infos) do
				if info.uuid == objInfo.uuid then
					infos[i] = objInfo
					break;
				end
			end
		end
	end
end

--[[
	unLock(int) 已解锁个数
	lock(int) 未解锁个数
	price 解锁的价格
]]
function FTAuctionModel:parseOwnSell( tbl )
	-- 我的出售
	local bagModel = self.control:getBagModel()
	tbl.info = tbl.info or {}
	self._dataOwnSell = tbl
	for i, info in ipairs(tbl.info) do
		local ftObj = info.ftObj
		bagModel:setBaseConfig(ftObj)
	end

	self:mergeLocalOpIndex()
end
--我的出售红点相关逻辑
function FTAuctionModel:initLocalOpIndex( ... )
	-- 初始化本地我的出售的商品操作数量
	-- 格式 12345;1|455678;2
	if self._dataLocalOpIndex then
		return
	end
	self._dataLocalOpIndex = {}
	local strIndex = cc.UserDefault:getInstance():getStringForKey(self._keyLocalOpIndex, "")
	local strItems = string.split(strIndex, '|')
	if #strItems>0 then
		for i,v in ipairs(strItems) do
			local itemArr = string.split(v, ';')
			if #itemArr>=2 then
				self._dataLocalOpIndex[itemArr[1]] = tonumber(itemArr[2])
			end
		end
	end
	-- dump(self._dataLocalOpIndex, 'initLocalOpIndex')
end

function FTAuctionModel:mergeLocalOpIndex(  )
	-- 合并本地我的出售商品数量
	local temp = {}
	local ownSellInfo = self._dataOwnSell.info or {}
	for i,v in ipairs(ownSellInfo) do
		temp[v.uuid] = v.opIndex or 0
	end
	for k,v in pairs(self._dataLocalOpIndex) do
		if not temp[k]  then
			self._dataLocalOpIndex[k] = nil
		end
	end
	-- dump(self._dataLocalOpIndex, 'mergeLocalOpIndex')
end

function FTAuctionModel:getLocalOpIndex( uuid )
	return tonumber(self._dataLocalOpIndex[uuid]) or 0
end

function FTAuctionModel:setLocalOpIndex( uuid, num )
	self._dataLocalOpIndex[uuid] = tonumber(num)
end

function FTAuctionModel:saveLocalOpIndex(  )
	if not self._dataLocalOpIndex then
		return
	end
	local temp = {}
	for k,v in pairs(self._dataLocalOpIndex) do
		table.insert(temp, k)
		table.insert(temp, ';')
		table.insert(temp, v)
		table.insert(temp, '|')
	end
	temp[#temp] = ''
	temp = table.concat(temp, '')
	cc.UserDefault:getInstance():setStringForKey(self._keyLocalOpIndex, temp)
	-- cc.UserDefault:getInstance():flush()
	Dprint('saveLocalOpIndex:', temp)
end

function FTAuctionModel:checkOpIndex(  )
	-- 检查有没有红点
	local ownSellInfo = self._dataOwnSell.info or {}
	for k,v in ipairs(ownSellInfo) do
		local nowNum = tonumber(v.opIndex or 0)
		local locNum = tonumber(self._dataLocalOpIndex[v.uuid] or 0)
		if locNum<nowNum then
			return true
		end
	end
	return false
end

function FTAuctionModel:getOwnSellList(  )
	-- 获取我的出售列表 state=1已上架，2已解锁，3可解锁，4不可解锁
	local res = {}
	local unLock = tonumber(self._dataOwnSell.unLock) or 0
	local lock = tonumber(self._dataOwnSell.lock) or 0
	local infos =  self._dataOwnSell.info or {}
	unLock = unLock - #infos
	for i, info in ipairs(infos) do
		info.state = 1
		table.insert(res, info)
	end
	for i = 1, unLock do
		local info = {state = 2}
		table.insert(res, info)
	end
	for i = 1, lock do
		local info = {state = 4}
		if i == 1 then
			info.state = 3
			info.price = self._dataOwnSell.price
		end
		table.insert(res, info)
	end
	return res
end

function FTAuctionModel:dealUnlockSell( tbl )
	-- 解锁上架的格子
	self._dataOwnSell.unLock = tbl.unLock
	self._dataOwnSell.lock = tbl.lock
	self._dataOwnSell.price = tbl.price
end

function FTAuctionModel:dealOff( tbl )
	-- 下架
	local uuid = tbl.uuid
	local temp = {}
	for i,v in ipairs(self._dataOwnSell.info) do
		if v.uuid ~= uuid then
			table.insert(temp, v)
		end
	end
	self._dataOwnSell.info = temp
	-- self._dataOwnSell.unLock = self._dataOwnSell.unLock+1
	--添加红点
	self:addMailRedPoint(1)
	--添加背包中阵法 走邮件
	-- local bagModel = self.control:getBagModel()
	-- bagModel:dealAddFTObj(tbl.ftObj)
end

function FTAuctionModel:dealPutOn( tbl )
	-- 上架
	local info = tbl.info
	local bagModel = self.control:getBagModel()
	bagModel:setBaseConfig(info.ftObj)
	table.insert(self._dataOwnSell.info, info)
	-- self._dataOwnSell.unLock = self._dataOwnSell.unLock-1
	--删除背包中的
	local bagModel = self.control:getBagModel()
	bagModel:dealDelFTObj(info.ballUuid) --阵法球uuid
end

function FTAuctionModel:parseOwnAuction( tbl )
	-- 我的竞标
	tbl.info = tbl.info or {}
	self._dataOwnAuction = tbl
	local bagModel = self.control:getBagModel()
	for i, info in ipairs(tbl.info) do
		local ftObj = info.ftObj
		bagModel:setBaseConfig(ftObj)
		info.collect = 1
	end
	--按时间顺序排序
	table.sort(tbl.info, function ( a,b )
		--已经被其他玩家高价竞拍，优先在“我的竞标”前面显示
		local stateA = tonumber(a.userState)
		local stateB = tonumber(b.userState)
		if stateA ~= stateB and stateA == 2 or stateB == 2 then
			return stateA>stateB
		end
		--endTime 结束时间戳
		return tonumber(a.endTime)<tonumber(b.endTime)
	end)
end

function FTAuctionModel:getOwnAuctionData(  )
	return self._dataOwnAuction
end

function FTAuctionModel:getOwnAuctionData(  )
	return self._dataOwnAuction
end

function FTAuctionModel:dealRecordObj( tbl )
	-- 处理我的贸易  我的竞拍战绩 记录里的ftobj
	local bagModel = self.control:getBagModel()
	tbl.info = tbl.info or {}
	local info = tbl.info
	for i,v in ipairs(info) do
		local ftObj = v.ftObj
		bagModel:setBaseConfig(ftObj)
	end
	table.sort( tbl.info, function ( a,b )
		return tonumber(a.endTime)>tonumber(b.endTime)
	end )
end

function FTAuctionModel:setMailFTObj( mailInfo )
	local bagModel = self.control:getBagModel()
	local v = mailInfo
	if not v.lv or tonumber(v.lv)<=0 then
		return
	end 
	local ftObj = {
		basicId = v.basicId,
		extraEffect = v.extraEffect,
		lv = v.lv,
		thisEffect = v.thisEffect,
		power = v.power
	}
	bagModel:setBaseConfig(ftObj)
	if not v.ftObj then
		v.ftObj = ftObj
	end
end
function FTAuctionModel:parseMails( tbl )
	-- 邮件列表
	local pageIndex = tbl.pageIndex
	tbl.info = tbl.info or {}
	self._dataMails.info = self._dataMails.info or {}
	if pageIndex == 0 then
		self._dataMails = tbl
	else
		self._dataMails.pageIndex = pageIndex
		for i,v in ipairs(tbl.info) do
			table.insert(self._dataMails.info, v)
		end
	end
	
	for i,v in ipairs(tbl.info) do
		self:setMailFTObj(v)
	end

	table.sort(self._dataMails.info, function ( a, b )
		return tonumber(a.cTime)>tonumber(b.cTime)
	end)

	self:updateMailRedPoint()
end

function FTAuctionModel:getMailsData(  )
	return self._dataMails
end

function FTAuctionModel:dealMailRead( tbl )
	-- 读邮件
	local mailsInfo = self._dataMails.info
	local info = tbl.info
	self:setMailFTObj(info)
	if info then
		for i,v in pairs(mailsInfo) do
			if v.uuid == info.uuid then
				mailsInfo[i] = info
				break
			end
		end
	end

	self:updateMailRedPoint()
end

function FTAuctionModel:dealMailReward( tbl )
	-- 领奖
	local Utils = Drequire('game.formationTrain.utils.Utils')
	local _, itemId = self.control:getAuctionItemInfo()
	local bagModel = self.control:getBagModel()
	local mailsInfo = self._dataMails.info
	local info = tbl.info
	local goods = {}
	if info then
		for i,v in pairs(mailsInfo) do
			if v.uuid == info.uuid then
				mailsInfo[i] = info
				if info.ftObj then
					--加入到背包
					bagModel:dealAddFTObj(info.ftObj)
					table.insert(goods, {tpe = 'ftObj', num = 1, param = info.ftObj})
				elseif info.itemObj then
					local itemObj = info.itemObj
					table.insert(goods, {tpe = 'goods', num = itemObj.num or 1, param = itemObj.itemId})
				else
					--道具
					self:setMailFTObj(info)
					table.insert(goods, {tpe = 'goods', num = info.returnCoin or 1, param = itemId})
				end
				break
			end
		end
	end

	Utils.flyReward(goods)
end

function FTAuctionModel:getAllMailRewardIDs(  )
	-- 获取所有未领取奖励的邮件ID  “uuid;uuid”
	local infos = self._dataMails.info or {}
	local res = {}
	for i,v in ipairs(infos) do
		if v.rewarded == '0' then
			table.insert(res, v.uuid)
			table.insert(res, ';')
		end
	end
	if #res>0 then
		res[#res] = ''
	end
	return table.concat(res, '')
end

function FTAuctionModel:dealMailAllRewardOld( tbl )
	-- 一键领奖阅读
	local Utils = Drequire('game.formationTrain.utils.Utils')
	local _, itemId = self.control:getAuctionItemInfo()
	local bagModel = self.control:getBagModel()
	local info = tbl.info
	self._dataMails.info = info
	local goods = {}
	if info then
		for i,v in pairs(info) do
			if v.ftObj then
				--加入到背包
				bagModel:dealAddFTObj(v.ftObj)
				table.insert(goods, {tpe = 'ftObj', num = 1, param = v.ftObj})
			else
				--道具
				self:setMailFTObj(v)
			end
		end
	end

	table.sort(self._dataMails.info, function ( a, b )
		return tonumber(a.cTime)>tonumber(b.cTime)
	end)

	self:updateMailRedPoint()

	Utils.flyReward(goods)
end

function FTAuctionModel:dealMailAllReward( tbl )
	-- 一键领奖阅读
	local Utils = Drequire('game.formationTrain.utils.Utils')
	local _, itemId = self.control:getAuctionItemInfo()
	local bagModel = self.control:getBagModel()
	local info = tbl.info  or {}
	local goods = {}
	local infoMap = {}
	--加道具
	for i,v in pairs(info) do
		infoMap[v.uuid] = v
		if v.ftObj then
			--加入到背包
			bagModel:dealAddFTObj(v.ftObj)
			table.insert(goods, {tpe = 'ftObj', num = 1, param = v.ftObj})
		elseif v.itemObj then
			--道具
			self:setMailFTObj(v)
			local itemObj = v.itemObj
			table.insert(goods, {tpe = 'goods', num = itemObj.num or 1, param = itemObj.itemId})
		else
			--白金币
			self:setMailFTObj(v)
			table.insert(goods, {tpe = 'goods', num = v.returnCoin or 1, param = itemId})
		end
	end
	--合并数据
	local mailsInfo = self._dataMails.info or {}
	for i,v in ipairs(mailsInfo) do
		if infoMap[v.uuid] then
			mailsInfo[i] = infoMap[v.uuid]
		end
	end

	table.sort(self._dataMails.info, function ( a, b )
		return tonumber(a.cTime)>tonumber(b.cTime)
	end)

	self:updateMailRedPoint()

	Utils.flyReward(goods)

end

--(int) status 0:没有可删除的邮件，1:删除了相应的邮件
--(Array) info 一键删除成功后，下发第一页邮件给客户端，用来刷新页面
function FTAuctionModel:dealMailAllDelete(tbl)
	-- 删除
	local uuids = tbl.uuids
	local isAll = (uuids == nil) --是否是一键删除
	if isAll then
		local info = tbl.info
		local status = tonumber(tbl.status)
		if status == 1 then
			tbl.pageIndex = 0
			self:parseMails(tbl)
		end
	else
		--删除
		uuids = string.split(uuids, ';')
		local uuidsMap = {}
		for i,v in ipairs(uuids) do
			uuidsMap[v] = true
		end
		local mailsData = self:getMailsData()
		mailsData.info = mailsData.info or {}
		local res = {}
		for k, v in ipairs(mailsData.info) do
			if not uuidsMap[v.uuid] then
				table.insert(res, v)
			end
		end
		mailsData.info = res
		self:updateMailRedPoint()
	end

end

function FTAuctionModel:getMailRedPoint(  )
	-- 获取邮件红点数量
	return tonumber(self._dataAuctionAll.unReaded) or 0
end

function FTAuctionModel:updateMailRedPoint(  )
	-- 更新红点的数量
	self._dataMails.info = self._dataMails.info or {}
	local num = 0
	for i,v in ipairs(self._dataMails.info) do
		if v.readed == '0' then
			num = num+1
		end
	end
	self._dataAuctionAll.unReaded = num

	gNotifierCenter:trigger(Events.FormationTrainMailRedPoint)
end

function FTAuctionModel:addMailRedPoint( num )
	-- 更新红点的数量
	local oldNum = tonumber(self._dataAuctionAll.unReaded) or 0
	self._dataAuctionAll.unReaded = oldNum+num
	gNotifierCenter:trigger(Events.FormationTrainMailRedPoint)
end

function FTAuctionModel:getPutOnItems(  )
	-- 获取上架的道具
	local configModel = self.control:getConfigModel()
	local auctionConfig = configModel:getAuctionDataConfig()
	local temp = {auctionConfig.wing_itemId}
	local res = {}
	--四个一组
	local idx = 0
	for i,v in ipairs(temp) do
		--检查数量
		local toolInfo = ToolController:call("getToolInfoByIdForLua",tonumber(v))
		if toolInfo:call('getCNT')>0 then
			local row = math.floor(idx/4)+1
			local col = idx%4+1
			res[row] = res[row] or {}
			res[row][col] = v
			idx = idx +1
		end
	end
	return res
end

function FTAuctionModel:dealQuickBuy(tbl)
	-- 扫货
	local ftObjs = tbl.ftObjs or {}
	local num = #ftObjs
	local bagModel = self.control:getBagModel()
	for i, info in ipairs(ftObjs) do
		local ftObj = info.ftObj
		bagModel:setBaseConfig(ftObj)
	end
	--刷新红点
	self:addMailRedPoint(num)
end

function FTAuctionModel:dealQuickAuction(tbl)
	-- 扫货 竞拍
	local ftObjs = tbl.ftObjs or {}
	local num = #ftObjs
	local bagModel = self.control:getBagModel()
	for i, info in ipairs(ftObjs) do
		local ftObj = info.ftObj
		bagModel:setBaseConfig(ftObj)
	end
end

function FTAuctionModel:getLeftQuickBuyNum(  )
	-- 免费玩家剩余的次数
	local configModel = self.control:getConfigModel()
	local maxNum = configModel:getAuctionDataConfig().quick_buy_free_times
	local usedNum = tonumber(self:getAuctionAllData().free_times) or 0
	return maxNum-usedNum
end

return FTAuctionModel