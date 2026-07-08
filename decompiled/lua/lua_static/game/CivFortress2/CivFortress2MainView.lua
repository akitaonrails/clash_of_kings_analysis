--[[
    文明堡垒分城建造界面
    2018.9.12   Awen
]]
local CivFortress2MainView = class("CivFortress2MainView",
    function()
	    return PopupBaseView:call("create")
    end
)
CivFortress2MainView.__index = CivFortress2MainView
local LuaAdController = require("game.controller.LuaAdController").getInstance()
-- -----------------------------------------------------------------------------------
function CivFortress2MainView:create( )
    local view = CivFortress2MainView.new()
    Drequire("game.CivFortress2.CivFortress2MainView_ui"):create(view, 5)
    if view:initView( ) then
        return view
    end
end

function CivFortress2MainView:initView( )
    if CivFortress2Controller:getStatus() == 4 then --4：掠夺中
        LuaController:flyHint("", "", getLang('E100339'))    --E100339=敌人掠夺中，不能进行建造
        return false
    end
    
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    --【Awen】暂时隐藏FAQ，等新页面建好再打开
    self.ui.m_btnHelp:setVisible(false)
    -- 
    self.ui.m_labelTitle:setString(getLang('310219'))   --310219=建筑列表
    self.ui.m_labelDetail:setString(getLang('310212'))  --310212=资源详情
    self.ui.m_labelGather:setString(getLang('310213'))  --310213=一键收取
    self.ui.m_labelName:setString(getLang('310000'))    --310000=文明堡垒

    -- 
    local _viewSize = self.ui.m_nodeList:getContentSize()
	self.m_tableView = cc.TableView:create(_viewSize)

	local cellSizeForTable = function(tab, idx)
		return self:cellSizeForTable(tab, idx)
	end
	local tableCellAtIndex = function(tab, idx)
		return self:tableCellAtIndex(tab, idx)
	end
	local numberOfCellsInTableView = function(tab)
		return self:numberOfCellsInTableView(tab)
	end

	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_nodeList:addChild(self.m_tableView)

    if not CCLoadSprite:call("getSF", "fortress2_one_key.png") then
        local spf = CCLoadSprite:call("loadResource", "item011.png")
        self.ui.m_pSpriteCollect:setSpriteFrame(spf)
        self.ui.m_pSpriteCollect:setScale(0.5)
    end
    -- 整理数据
    self.v_data = {
        {
            title = getLang('310214'),    --310214=普通矿区
            buildings = {},
        },
        {
            title = getLang('310215'),    --310215=高级矿区
            buildings = {},
        }
    }

    for k,v in pairs(CivFortress2Controller:getPositionData()) do
        if v.type == '11' then  -- 普通矿区
            table.insert(self.v_data[1].buildings, {pos=tonumber(v.position), unlock=(v.unlock=='1'),type=1})
        elseif v.type == '12' then  -- 高级矿区
            table.insert(self.v_data[2].buildings, {pos=tonumber(v.position), unlock=(v.unlock=='1'),type=2})
        end
    end
    
    for i,v in pairs(self.v_data) do
        table.sort(v.buildings, function(a,b)
            local _posA = tonumber(a.pos) or 0
            local _posB = tonumber(b.pos) or 0
            return _posA < _posB
        end)
    end

    -- 解锁等级
    local _xmlUnlockData = CCCommonUtilsForLua:getGroupByKey("position_unlock_2nd")
    local _unlockData = {}
    for k,v in pairs(_xmlUnlockData) do
        _unlockData[v.position] = {level = v.lv, id = v.id, quick_building = v.quick_building, pre_id = v.pre_id}
    end
    dump(_unlockData,"CivFortress2MainView:initView _unlockData")

    for i,v in pairs(self.v_data) do
        for ii,vv in pairs(v.buildings) do
            if (not vv.unlock) then
                vv.unlockLevel = tonumber(_unlockData[tostring(vv.pos)].level) or 0
                vv.tileId = _unlockData[tostring(vv.pos)].id
                if _unlockData[tostring(vv.pos)].quick_building then
                    vv.quick_building = _unlockData[tostring(vv.pos)].quick_building
                end
                if _unlockData[tostring(vv.pos)].pre_id then
                    vv.pre_id = _unlockData[tostring(vv.pos)].pre_id
                end
            end
        end
    end
    self.ui.m_nodeAd:setVisible(false)    
    LuaAdController:initAd(AD_TYPE.CIVI_CRYSTAL)
    LuaAdController:getData({AD_TYPE.CIVI_CRYSTAL})
    -- 如果已经取过数据就不请求了
    if FunBuildController:call("getFunBuildForCivByPos", 100) == nil or CivFortress2Controller:getReGet() then
        FunBuildController:call("reqCivFortressInfo")
        CivFortress2Controller:setReGet(false)
    else
        self:refresh()
    end
    return true
end

function CivFortress2MainView:refresh(  )
    Dprint("CivFortress2MainView:refresh")
    -- 刷新文明堡垒
    self.ui.m_nodeCiv:removeAllChildren()
    local _node = Drequire("game.CivFortress2.CivFortress2MainCell2"):create({pos=100, unlock=true, type=0})
    self.ui.m_nodeCiv:addChild(_node)
    
    _node:refresh()  
    _node:showTool()
    self.m_tableView:reloadData()
    self.m_tableView:setContentOffset(cc.p(0, self.ui.m_nodeList:getContentSize().height - self.m_tableView:getContentSize().height))
    
    -- 刷新广告
	local _isCanPlay = LuaAdController:isCanPlay(AD_TYPE.CIVI_CRYSTAL)
	if _isCanPlay then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
		self:updateAd()
		self.m_adSchedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateAd() end, 1, false)
	end
end

function CivFortress2MainView:cellSizeForTable(tab, idx)
    Dprint("CivFortress2MainView-table:cellSizeForTable", idx)
    idx = idx + 1
	if (idx > #self.v_data) then
		return 0, 0
	end
    local _height = 50 + math.ceil((#self.v_data[idx].buildings) / 3) * 300
    return 640, _height
end

function CivFortress2MainView:tableCellAtIndex(tab, idx)
    idx = idx + 1
	--Dprint('CivFortress2MainView-table:tableCellAtIndex', idx, #self.v_data)
    if (idx > #self.v_data) then
		return nil
	end

	local cell = tab:dequeueCell()
    if cell then
		cell:setData(self.v_data[idx])
	else
		cell = Drequire("game.CivFortress2.CivFortress2MainCell1"):create(self.v_data[idx])
	end
	return cell
end

function CivFortress2MainView:numberOfCellsInTableView(tab)
	if self.v_data then
		return #self.v_data
	end
	return 0
end


function CivFortress2MainView:onEnter()
    registerScriptObserver(self, self.refresh, 'CivFortress2MainView:refresh')
    registerScriptObserver(self, self.onClickBack, 'CivFortress2MainView:onClickBack')
    -- 
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        CivFortress2Controller:startScheduler()
    end
    registerScriptObserver(self, self.refresh, 'msg.getAdReward.refresh')
    registerScriptObserver(self, self.refresh, "LuaAdController:adsFinishPreload")
end

function CivFortress2MainView:onExit()
    unregisterScriptObserver(self, 'CivFortress2MainView:refresh')
    unregisterScriptObserver(self, 'CivFortress2MainView:onClickBack')
    if self.m_adSchedule then
		self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
    end
    unregisterScriptObserver(self, 'msg.getAdReward.refresh')
    unregisterScriptObserver(self, "LuaAdController:adsFinishPreload")
end

function CivFortress2MainView:onTouchBegan(x, y)
    return true
end

function CivFortress2MainView:onTouchMoved(x, y)
end

function CivFortress2MainView:onTouchEnded(x, y)
    Dprint("CivFortress2MainView:onTouchEnded")
end

-- 点击帮助
function CivFortress2MainView:onClickBtnHelp(  )
    Dprint("CivFortress2MainView:onClickBtnHelp")
    LuaController:call("showFAQ", "45277")
end

-- 点击详情
function CivFortress2MainView:onClickBtnDetail(  )
    Dprint("CivFortress2MainView:onClickBtnDetail")
	local view = Drequire("game.city.MainCityView"):create(FUN_CIV_BUILD_MAIN_ID)
	PopupViewController:addPopupInView(view)
end

-- 点击一键收集
function CivFortress2MainView:onClickBtnGather(  )
    Dprint("CivFortress2MainView:onClickBtnGather")
    CivFortress2Controller:reqOneKeyGather()
end

-- 返回
function CivFortress2MainView:onClickBack(  )
    Dprint("CivFortress2MainView:onClickBack")
    CivFortress2Controller:stopScheduler()
	PopupViewController:call("removeAllPopupView")
end

-- 更新广告倒计时
function CivFortress2MainView:updateAd()
	local _offset = LuaAdController:getNextAdStamp() - getTimeStamp()
    local adInfo = LuaAdController:getDataByTypes(AD_TYPE.CIVI_CRYSTAL)
	if adInfo and adInfo.open > 0 and adInfo.cur < adInfo.max then
		self.ui.m_nodeAd:setVisible(true)
		-- self.ui.m_btnAd:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAd:setString(format_time(_offset))
		else
			self.ui.m_labelAd:setString(string.format('%d/%d', adInfo.max - adInfo.cur, adInfo.max))
		end
	else
		self.ui.m_nodeAd:setVisible(false)
	end

	if self.ui.m_nodeAd:isVisible() == false then
		if self.m_adSchedule then
			self:getScheduler():unscheduleScriptEntry(self.m_adSchedule)
		end
	end
end

--播放视频广告
function CivFortress2MainView:onClickBtnAd()
    local adInfo = LuaAdController:getDataByTypes(AD_TYPE.CIVI_CRYSTAL)
    local info = { 
		type = AD_TYPE.CIVI_CRYSTAL,
		rewardId = LuaAdController:getCurRewardId(adInfo), 
		curTime = adInfo.cur, 
		maxTime = adInfo.max, 
		nextAdStamp = LuaAdController:getNextAdStamp()
	}
    local view = Drequire("game.CommonPopup.ADRwdShowView"):create(info)
    PopupViewController:addPopupView(view)
end

return CivFortress2MainView