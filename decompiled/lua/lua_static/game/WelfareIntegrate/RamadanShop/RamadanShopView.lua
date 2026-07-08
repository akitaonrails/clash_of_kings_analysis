local RamadanShopView =class("RamadanShopView",cc.Node)

function RamadanShopView:create(id, viewSize) 
    local view = RamadanShopView.new()
    Drequire("game.WelfareIntegrate.RamadanShop.RamadanShopView_ui"):create(view,1,viewSize)
    if view:initView(viewSize) == false then
        return nil
    end
    return view
end
function RamadanShopView:ctor()
    self.ctrl = require("game.WelfareIntegrate.RamadanShop.RamadanShopController").getInstance()
end


function RamadanShopView:onEnter()

    registerScriptObserver(self, self.refreshView, "Ramadan_shop")
    registerScriptObserver(self, self.update, "RamadanShopView:update")
end

function RamadanShopView:onExit()

    unregisterScriptObserver(self, "Ramadan_shop")
    unregisterScriptObserver(self,"RamadanShopView:update")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    if self.v_RefreshScheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_RefreshScheduleId)
    end
end

function RamadanShopView:initView(actId)
    local size = self.ui.m_listTableView:getViewSize()
    self.ui.m_listTableView:setViewSize(cc.size(size.width, self.ui.m_nodeListTop:getPositionY() - 60))

    CCLoadSprite:call("loadDynamicResourceByName", "RamadanShop_face") 
    self.limit =0
    self.ctrl = require("game.WelfareIntegrate.RamadanShop.RamadanShopController").getInstance()
    self.ctrl:reqShopData("131")

    self.ui.m_supplyBtn:setEnabled(false)
    self.ui.m_limitBtn:setEnabled(true)
    local xmlData = self.ctrl:getStrArray()
    self.ui.m_SupplyName:setString(getLang(xmlData[2]))--斋月特供
    self.ui.m_LimitName:setString(getLang(xmlData[3]))--斋月限定
    self.ui.m_lbDescribe1:setString(getLang(xmlData[4]))
    self.ui.m_lbDescribe2:setString(getLang(xmlData[5]))
    self.ui.m_lbDescribe1:setColor(cc.c3b(208, 124, 68))
    self.ui.m_lbDescribe2:setColor(cc.c3b(208, 124, 68))
    self.ui.m_labelStamp:setColor(cc.c3b(236,220,170))

    self.ui.m_lbDescribe2:setVisible(false)
    return true
end


function RamadanShopView:onClickTip()
    -- LuaController:call("showFAQ","45330")

    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.ctrl:getStrArray()[6]))
    PopupViewController:addPopupView(view)
    --  local tbl = {}
    --  tbl["content"] = getLang("52575291")
    --  tbl["title"] = getLang("108730")
    --  local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    --  PopupViewController:addPopupView(view)
 end 

function RamadanShopView:refreshView(limit)
    if self.limit ==1 then
        limit=1
    end

    local spr = CCLoadSprite:call("createSprite",self.ctrl.iconSprName)
    if spr then
        spr:setScale(0.5)
        self.ui.m_iconSpr:addChild(spr)
    end
    
    local index = 0
    self.storeData={}
    if limit~=1 then
        for i,v in ipairs(self.ctrl.supplyData) do
            index = math.floor((i-1) / 2) + 1
            if not  self.storeData[index] then
                self.storeData[index] = {}
            end
            table.insert(self.storeData[index],v)
        end
        self.ui:setTableViewDataSource("m_listTableView",self.storeData)
    else
        for i,v in ipairs(self.ctrl.limitData) do
            index = math.floor((i-1) / 2) + 1
            if not  self.storeData[index] then
                self.storeData[index] = {}
            end
            table.insert(self.storeData[index],v)
        end
        self.ui:setTableViewDataSource("m_listTableView",self.storeData)
    end

    --local cnt = getToolCount(self.ctrl.costItem)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.ctrl.costItem))
    if tinfo then
        self.ownGold = tinfo:call("getCNT")
    else
        self.ownGold = 0
    end
    self.ui.m_lbStoreCoin:setString(tostring(self.ownGold))

end

function RamadanShopView:onSupplyClick()
    self.ui.m_supplyBtn:setEnabled(false)
    self.ui.m_limitBtn:setEnabled(true)
    self.ui.m_lbDescribe1:setVisible(true)
    self.ui.m_lbDescribe2:setVisible(false)
    self.limit =0
    self:refreshView()
end
--切换到斋月限定
function RamadanShopView:onLimitClick()
    self.ui.m_supplyBtn:setEnabled(true)
    self.ui.m_limitBtn:setEnabled(false)
    self.ui.m_lbDescribe1:setVisible(false)
    self.ui.m_lbDescribe2:setVisible(true)
    self.limit =1
    self:refreshView(1)

end

function RamadanShopView:update()
    -- 剩余时间
    self.v_endTime = (tonumber(self.ctrl.v_endTime) or 2199990000000) / 1000
    local _stamp = GlobalData:call("getTimeStamp")
    if self.v_endTime > GlobalData:call("getTimeStamp") then
        self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
    end

    self.v_refreshTime =(tonumber(self.ctrl.m_nextRefreshTime) or 2199990000000) / 1000
    if self.v_refreshTime > GlobalData:call("getTimeStamp") then
        self:updateTime( )
        if self.v_RefreshScheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_RefreshScheduleId)
        end
        self.v_RefreshScheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime() end, 1, false)
    end
end

--更新特供商城刷新时间
function RamadanShopView:updateTime()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_refreshTime - _stamp
    if _time >= 0 then
        self.ui.m_lbDescribe1:setString(getLang(self.ctrl:getStrArray()[4])..format_time(_time))
    else
        if self.v_RefreshScheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_RefreshScheduleId)
        end
    end
end


function RamadanShopView:refreshSpine()
    local rootPath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	self.json = rootPath .. "RamadanShop.json"
	self.atlas = rootPath .. "sk_RamadanShop.atlas"
    -- isFileExist判断文件是否存在
    if cc.FileUtils:getInstance():isFileExist(self.json) and cc.FileUtils:getInstance():isFileExist(self.atlas) then
        dump("json和atlas文件存在")
        if not  self.animationObj then
            local animationObj =IFSkeletonAnimation:call("create",self.json,self.atlas)
            if animationObj then
                dump("animationObj创建成功")
                --将骨骼（bones）、资源槽（slots）或两者重置为装配动作（setup pose）
                animationObj:setToSetupPose()
    
                animationObj:setLocalZOrder(5)
                self.ui.m_spineNode:addChild(animationObj)
            end
            self.animationObj = animationObj
        end
        self.animationObj:setAnimation(0,"animation",true)

    end
end


-- 更新活动剩余时间
function RamadanShopView:updateStamp()
	local _stamp = GlobalData:call("getTimeStamp")
    local _time = self.v_endTime - _stamp
    if _time >= 0 then
        self.ui.m_labelStamp:setString(getLang("671104")..format_time(_time))
    else
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

return RamadanShopView