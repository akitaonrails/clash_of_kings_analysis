-- @Author:fenghaibin 
-- @Date: 2020-03-27
-- @Description: 每日礼包组 主页面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DailyRechargeGreenView = class("DailyRechargeGreenView", function()
    return cc.Layer:create()
end)

function DailyRechargeGreenView:create(viewSize)
    local view = DailyRechargeGreenView.new()
    Drequire("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenView_ui"):create(view, 0, viewSize)
    view.ctl = require("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenMgr").getInstance()
    if view:initView(viewSize) then
        return view
    end
    return false
end

function DailyRechargeGreenView:initView()
    self.ui.m_ConditonLabel:setVisible( false )
    if table.isNilOrEmpty( self.ctl.m_curData ) then 
        return 
    end
    local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_FOR_INDEX)
    tv:registerScriptHandler(function(tab, idx) 
        return self:tableCellAtIndex(view, idx) end, 
        cc.TABLECELL_SIZE_AT_INDEX)  
    tv:registerScriptHandler(function(tab, idx) 
        return self:libaoTblCellSizeForTable(view, idx) end, 
        cc.TABLECELL_SIZE_FOR_INDEX)  

    self.ctl:reqData()

    self.ui.m_tipsLbl:setString(getLang("350454"))  -- 350454=每日回馈好礼
    return true
end

function DailyRechargeGreenView:initRwdTableList()
    if not self.isInitRwdTableList then
        self.isInitRwdTableList = true
        local tblRwdList = self.ctl:getFreeReward()
        if tblRwdList then 
            self.ui:setTableViewDataSource("m_listTableViewRwd", tblRwdList.data)
        end
    end
end

function DailyRechargeGreenView:libaoTblCellSizeForTable(tab, idx)
    local index = idx + 1
    local width, height = 640, 120
    local rwdData = self.exchangeList[index]
    if not table.isNilOrEmpty( rwdData ) and not string.isNilOrEmpty(rwdData.item) then
        local p_arr = string.splitNSep( rwdData.item, "|;" )
        local rewardNum = p_arr and #p_arr or 0
        local raw_num = math.ceil( rewardNum / 5 - 1 )
        raw_num = raw_num > 0 and raw_num or 0
        height = height + 80 * raw_num
    else
        return 640, 200
    end
    return width, height
end

function DailyRechargeGreenView:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local rwdData = self.exchangeList[index]
    local width, height = self:libaoTblCellSizeForTable(tab, idx)
    local cellClass = Drequire("game.WelfareIntegrate.dailyRechargeGreen.DailyRechargeGreenCell")

    local function callback(payIdx)
        self.selectPayIdx = payIdx
    end
    local cell = cellClass:create(idx,{width=width, height=height},callback)
    cell:refreshCell(rwdData, idx, self.selectPayIdx==idx)
    return cell
end

function DailyRechargeGreenView:parseData()
    self.exchangeList = self.ctl:processData()
    self.alreadyBuySomeone = self.ctl:getIsAlreadyBuySomeone()
    self.isFreeRewarded = self.ctl:getIsFreeRewarded()
end

function DailyRechargeGreenView:refreshTipMsg()
    self:pushUpdateTipCountMsg()
    if self.isFreeRewarded == "1" then
        self.ui.m_getTipBG:setVisible( false )
        self.ui.m_btnGetReward:setEnabled( false )
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101312")) -- 101312=已领取
    else
        self.ui.m_getTipBG:setVisible( true )
        self.ui.m_btnGetReward:setEnabled( true )
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("101313")) -- 101313=领取
    end
end

function DailyRechargeGreenView:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateDailyRechargeGreen"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function DailyRechargeGreenView:refreshView()
    self.ui.m_pNodePic:removeAllChildren()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    local spr,isdefault = getSafeSprite("DailyRechargeBg.png","kingRoad_picBG2.png")
    if isdefault then
        spr:setScale(1.04)
    end
    if spr then
        self.ui.m_pNodePic:addChild(spr)
    end

     if CCCommonUtilsForLua:isFunOpenByKey("daily_pay_first") then --去掉首冲
        self.ui.m_nodeBoxIcon:removeAllChildren()
        local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
        if view then 
            view:setInfoNodePos(-580, 100)
            local icon = "bigSell_guan.png" 
            if self.alreadyBuySomeone or (not LiBaoController.getInstance().firstPaySign) then 
                icon = "bigSell_kai.png"
                view:setCustomLableInfo(getLang("9200218"))
            end
            local spr = CCLoadSprite:call("createSprite", icon)
            view:showOldBtnIcon(false)
            view:setNewBtnBgIcon(spr)
            self.ui.m_nodeBoxIcon:addChild(view, 2)
        end
    end
   
    self.ui:setTableViewDataSource("m_listTableView", self.exchangeList)
end

function DailyRechargeGreenView:onGetRwdClicked(pSender)
    if utils.delayClickBtn( pSender, 2 ) then
		return
    end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ctl:reqFreeReward()
end

function DailyRechargeGreenView:payFinished()
    self.ui.m_nodeBoxIcon:removeAllChildren()
    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
    if view then 
        local spr = CCLoadSprite:call("createSprite", "bigSell_kai.png")
        view:setInfoNodePos(-580, 100)
        view:setCustomLableInfo(getLang("9200218"))
        view:showOldBtnIcon(false)
        view:setNewBtnBgIcon(spr)
        self.ui.m_nodeBoxIcon:addChild(view, 2)
    end
    self.ctl:reqData()
end

function DailyRechargeGreenView:refreshData( )
    self:parseData()
    self:initRwdTableList()
    self:refreshView()
    self:refreshTipMsg()
end

function DailyRechargeGreenView:onEnter()
    registerScriptObserver(self, self.refreshData, GOLDEXCHANGE_SHOW_COMMAND)
    registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
    self.ctl:getInfoEvent():add(self.refreshData,self)
end

function DailyRechargeGreenView:onExit()
    unregisterScriptObserver(self, GOLDEXCHANGE_SHOW_COMMAND)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    self.ctl:getInfoEvent():remove(self.refreshData,self)
end

return DailyRechargeGreenView

