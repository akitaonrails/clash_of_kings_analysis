-- @Author: yanwei
-- @Date:   2019-12-30 16:43:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-27 11:51:31
-- 新的阵法控制管理类 单例
local FormationTrainCtr = class('FormationTrainCtr')
local ctrInstance = ctrInstance or nil
--全局变量
local AuctionTab = {
	TabAuction = 'TabAuction',
	TabSell = 'TabSell',
	TabCollect = 'TabCollect',
	TabShop = 'TabShop'
}
--拍卖行商品类型
FormationTrainCtr.AuctionType = {
	AuctionFTObj = 1,--阵法
	AuctionItem = 2--羽毛
}

function FormationTrainCtr.getInstance(  )
	if not ctrInstance then
		ctrInstance = FormationTrainCtr.new()
		ctrInstance:init()
	end
	return ctrInstance
end

function FormationTrainCtr:ctor(  )
	self.clickChangeItemPos = nil --选中阵法变更、传承的位置
	self.clickAuctionPutOnItemPos = nil --拍卖行上架选中位置
	self.clickPoolIdx = 1 --阵法奖池下标
	self.auctionTab = AuctionTab.TabAuction --当前所处阵法拍卖行的页签
end

function FormationTrainCtr:init(  )
	--监听消息
	registerScriptObserver(self, self.onEnterBackGround, "app.enter.background")
	--Model
	local FTConfigModel = Drequire('game.formationTrain.models.FTConfigModel')
	self.m_configModel = FTConfigModel:create() --本地配置
	local FTBagModel = Drequire('game.formationTrain.models.FTBagModel')
	self.m_bagModel = FTBagModel:create('formationTrain.bag') --背包
	local FTAuctionModel = Drequire('game.formationTrain.models.FTAuctionModel')
	self.m_auctionModel = FTAuctionModel:create()

	--发送消息的类
	local FormationTrainCmd = Drequire('game.formationTrain.models.FormationTrainCmd')
	self.m_cmdManager = FormationTrainCmd:create()
	local FTAuctionCmd = Drequire('game.formationTrain.models.FTAuctionCmd')
	self.m_auctionCmd = FTAuctionCmd:create()
end

function FormationTrainCtr:onEnterBackGround(  )
	Dprint('onEnterBackGround')
	self.m_auctionModel:saveLocalOpIndex()
end

-- 解析dataconfig
function FormationTrainCtr:parseDataConfig( dataConfig )
    if dataConfig then
        local item = dataConfig:objectForKey("formation_train")
        if item then
            self.m_configModel:initDataConfig(dictToLuaTable(item))
		end
		item = dataConfig:objectForKey("formation_train_draw")
		if item then
			self.m_configModel:initDrawDataConfig(dictToLuaTable(item))
		end
	end
end

function FormationTrainCtr:getCmdManager(  )
	return self.m_cmdManager
end

function FormationTrainCtr:getConfigModel(  )
	return self.m_configModel
end

function FormationTrainCtr:getBagModel(  )
	return self.m_bagModel
end

function FormationTrainCtr:getAuctionModel( ... )
	return self.m_auctionModel
end

function FormationTrainCtr:getAuctionCmd( ... )
	return self.m_auctionCmd
end

function FormationTrainCtr:canMerge( ftObj )
	-- 能否进行合成
	local pageState = self.m_bagModel:getPageStateByIdx(ftObj.page)
	if pageState == 1 then
		--9700221=该阵法正在使用中
		LuaController:flyHint("", "", getLang('9700221'))
		return false
	end
	--检查是否能合成
	if ftObj.cannotMerge == '1' then
		--9712275=特殊阵法，无法参与合成。
		LuaController:flyHint("", "", getLang('9712275'))
		return false
	end
	return true
end

function FormationTrainCtr:checkLastMerge(  )
	-- 处理上次的合成
	--[[
		merge(obj)
		first(String)	主体阵法球的uuid
		second(String)	次要阵法球的uuid
		third(String)	合成出的basicId
		thirdEffect(String)	合成那个阵法球的固定属性
		newEffect(String)	合成那个阵法球的随机属性
	]]
	local merge = self.m_bagModel:getLastMerge()
	if merge then
		local firstObj = self.m_bagModel:getFtObjByUUID(merge.first)
		local secondObj = self.m_bagModel:getFtObjByUUID(merge.second)
		local FTSelectView = Drequire('game.formationTrain.main.FTSelectView')
		PopupViewController:addPopupInView(FTSelectView:create(firstObj, secondObj, merge))
		return true
	else
		return false
	end
end

--出征界面提供默认阵法，无可选项返回 ""
function FormationTrainCtr:setBattleSel(dict, isSkip)
	local res = ''
	if isSkip then
		if utils.isAppVersionBigThan('10.08') then
			isSkip = false
		end
	end
	if isFunOpenByKey('formation_train_close_1') and not isSkip then
		dict:setObject(CCString:create(res),"aormationId")
		return
    end
	local page = self.m_bagModel:getBestPage()
	if page>0 then
		res = page
	end
	dict:setObject(CCString:create(res),"aormationId")
end

--出征界面选择阵法
function FormationTrainCtr:checkAormationState(dict)
    local dictData = dictToLuaTable(dict)
    if dictData.aormationId ~= nil then
        local Id = dictData.aormationId
        local info = self.m_bagModel:getPageByIdx(Id)
        if info then
            local state = tonumber(info.state)
            if state == 0 then--空闲
                CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(Id))
            elseif state == 1 then--出征中                
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700221"))
                -- CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(""))
            end
        else
        	-- --老阵法ID
        	-- CCCommonUtilsForLua:call("flyHint", "", "", getLang("9700221"))
            -- CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(""))
        end
    end
end

--获取服务器的推送
--[[
push.formation.train.state  新版阵法状态推送
  page(int)  哪页阵法
  state(int)  状态，0空闲 1出征
]]
function FormationTrainCtr:onPushFTState(data)
	-- dump(data, 'onPushFTState--')
    local id = data.page
    local state = data.state or 1
    self.m_bagModel:changePageState(id, state) 
end

function FormationTrainCtr:getPageNameByIdx( idx, show )
	-- 获取某一页的阵法名
	return self.m_bagModel:getPageNameByIdx(idx,show) or ''
end

function FormationTrainCtr:checkFTLevelOpen(  )
	-- 检查阵法等级是否开启
	local openLevel = self.m_configModel:getFTOpenLevel()
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv>=openLevel then
    	return true
    end
    return false
end

function FormationTrainCtr:todoFormationTrain( dict )
	-- c调用的获取信息或者执行操作 todo_formationTrain
	local tbl = dictToLuaTable(dict)
	local action = tbl.action
	if action == 'get_page_name' then
		--获取阵法页名字
		local idx = tbl.aormationId
		local pageName = self.m_bagModel:getPageNameByIdx(idx) or ''
		dict:setObject(CCString:create(pageName), 'pageName')
	elseif action == 'set_battleSel' then
		self:setBattleSel(dict, true)
	elseif action == 'get_drawState' then
		if not self.m_bagModel:isLoadDone() or not self:checkFTLevelOpen() then
			dict:setObject(CCString:create('0'), 'show')
			return
		end
		local pic2 = self.m_bagModel:getPoolPic2()
		dict:setObject(CCString:create('1'), 'show')
		dict:setObject(CCString:create(pic2), 'pic')
	elseif action == 'open_ftLuckDraw' then
		self:jumpView('luck')
	end
end

function FormationTrainCtr:getValueByValueType( value, valuetype )
	-- 根据值类型返回值的表现字符串
	local num = tonumber(value)
	valuetype = tonumber(valuetype)
	local extra = ''
	if valuetype == 1 then
		extra = '%'
	elseif valuetype == 2 then
		extra = '%'
		num = num/10
	end
	return table.concat({num, extra}, '')
end

function FormationTrainCtr:jumpView(key)
	if FunOpenController:isUnlock("fun_formation", true) == false then
		return
	end
	-- 跳转阵法相关的界面
	if isFunOpenByKey('new_formation_train') then
		--新的阵法UI
		if key == 'bag' then
			local view = Drequire('game.formationTrain.new.FTNewView'):create(3)
			PopupViewController:addPopupInView(view)
		elseif key == 'main' then
			local view = Drequire('game.formationTrain.new.FTNewView'):create(2)
			PopupViewController:addPopupInView(view)
		elseif key == 'luck' then
			local view = Drequire('game.formationTrain.new.FTNewView'):create(1)
			PopupViewController:addPopupInView(view)
		end
	else
		if key == 'bag' then
			local view = Drequire('game.formationTrain.bag.FTBagView'):create()
            PopupViewController:addPopupInView(view)
		elseif key == 'main' then
			local FTMainView = Drequire('game.formationTrain.main.FTMainView')
            local view = FTMainView:create()
            PopupViewController:addPopupInView(view, false)
		elseif key == 'luck' then
			local FTLuckDrawView = Drequire('game.formationTrain.luck.FTLuckDrawView')
            local view = FTLuckDrawView:create()
            PopupViewController:addPopupInView(view, false)
		end
	end
end

-------------拍卖行相关-------------
--标志在哪个标签页
function FormationTrainCtr:setAuctionTab( name )
	self.auctionTab = name
end

function FormationTrainCtr:getAuctionTab(  )
	return self.auctionTab
end

function FormationTrainCtr:dealAuctionErr( tbl )
	--竞拍或者一口价异常处理
	--goodsState 0在售 1下架 
	tbl.info = tbl.info or {}
	local state = tonumber(tbl.info.goodsState)
	local uuid = tbl.info.uuid
	if state == 1 then
		if self.auctionTab == AuctionTab.TabAuction then
			--删除
			self.m_auctionModel:deleteItem(uuid)
			gNotifierCenter:trigger(Events.FTAuctionAuctionAll)
		elseif self.auctionTab == AuctionTab.TabSell then
			--重新请求
			self.m_auctionCmd:reqOwnSellCmd()
		elseif self.auctionTab == AuctionTab.TabCollect then
			--删除
			self.m_auctionModel:deleteItem(uuid)
			gNotifierCenter:trigger(Events.FTAuctionOwnAuction)
		end
	elseif state == 0 then
		--刷新
		self.m_auctionModel:refreshItem(tbl)
		gNotifierCenter:trigger(Events.FTAuctionRefreshItem, tbl)
	end
end

function FormationTrainCtr:parseAuctionDataConfig( dict )
	-- 阵法的固定配置
	local item = dict:objectForKey("ftAuctionInfo")
    if item then
        item = dictToLuaTable(item)
        if not table.isNilOrEmpty(item) then
            self.m_configModel:initAuctionDataConfig(item)
        end
    end
end

function FormationTrainCtr:setAuctionItem( spr, limit )
	-- 阵法拍卖行道具Id
	limit = limit or 30
	local toolInfo = self:getAuctionItemInfo()
	if toolInfo then
        local num = toolInfo:call("getCNT")
        local icon = toolInfo:getProperty("icon") .. ".png"
        spr:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, limit, true)
    end

end

function FormationTrainCtr:getAuctionItemInfo(  )
	-- 获取阵法道具Id
	local itemId = self.m_configModel:getAuctionDataConfig().coinId
	itemId = tonumber(itemId)
	local toolInfo = ToolController:call("getToolInfoByIdForLua", itemId)
	return toolInfo, itemId
end

function FormationTrainCtr:checkAuctionItemEnough( need )
	-- 检测阵法拍卖行货币是否充足
	need = tonumber(need) or 0
	local toolInfo, itemId = self:getAuctionItemInfo()
	local total = 0
	if toolInfo then
        total = toolInfo:call("getCNT")
    end
    if total>=need then
    	return true
    else
    	-- LuaController:flyHint("", "", getLang('102198'))-- 102198=道具不足
    	--跳转来源
    	local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
		if view then
			PopupViewController:call("addPopupView", view)
	    end
    	return false
    end
end

function FormationTrainCtr:checkQuickBuyCard()
	-- 自动扫货的周卡
	local statusId = '22606260'
	local statusMap = GlobalData:call("shared"):getProperty("statusMap")
	local nowTime = GlobalData:call("getWorldTime")
	local endTime = atoi(statusMap[atoi(statusId)])
	local leftTime = endTime - nowTime
	return leftTime>0, leftTime
end

function FormationTrainCtr:purge(  )
	unregisterScriptObserver(self, "app.enter.background")
	ctrInstance = nil
end

return FormationTrainCtr