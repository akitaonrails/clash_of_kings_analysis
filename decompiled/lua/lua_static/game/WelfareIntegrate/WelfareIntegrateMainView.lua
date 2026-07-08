--[[ 
    日常奖励界面
 ]]
local WelfareIntegrateMainView = class("WelfareIntegrateMainView",
    function()
        return PopupBaseView:create()
    end
)
WelfareIntegrateMainView.__index = WelfareIntegrateMainView


-- params
-- { 
--    firstViewKey="key_of_view", --要显示的view的key 
--    orientationCard="id_of_card", --月卡切页所需要定位的月卡ID
-- }
function WelfareIntegrateMainView:create(params)
    local view = WelfareIntegrateMainView.new(params)
    Drequire("game.WelfareIntegrate.WelfareIntegrateMainView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
  	return ret
end

function WelfareIntegrateMainView:ctor(params)
    self.initParams = params

    if GlobalDataCtr.checkIsGreenServer() and self.initParams and not string.isNilOrEmpty(self.initParams.firstViewKey) then
        local allCtrls = require("game.WelfareIntegrate.WelfareIntegrateMainController").getAllCtrlers()
        for i, data in ipairs(allCtrls) do
            if data.key == self.initParams.firstViewKey and data.tag == "1" then
                self.initParams.fromType = 1
                self.initParams.title = getLang("52666229")
                break
            end
        end
    end

    if self.initParams and self.initParams.firstViewKey == "integrateMonthCard" then
        require("game.LiBao.MonthCard.MonthCardController").getInstance():setOrientationCard(params.orientationCard)
    end
end

function WelfareIntegrateMainView:initView()
    if self:init(true, 0) == false then
		dump("WelfareIntegrateMainView init error")
    	return false
	end
    if CCCommonUtilsForLua:isFunOpenByKey("quest_group_mode") and GlobalDataCtr.checkIsGreenServer() 
        and (self.initParams and self.initParams.fromType == 1) and not FunOpenController:isOpen(FUN_ICON_UI_Welfare)  then
		LuaController:flyHint("","",getLang("53139827"))
        return false
	end

    require("game.LiBao.MonthCard.MonthCardController").getInstance():accessOpenViewFlag(true)
    self.MonthFundCtl = require("game.CommonPopup.MonthFundView.MonthFundController").getInstance()
    self.previewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
    self:registerTouchFuncs()
    self:setHDPanelFlag(true)
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    self:initHeadTableView()
    return true
end

function WelfareIntegrateMainView:onEnter()
    local title = (self.initParams and self.initParams.title) or getLang("133104")--133104=日常奖励
    self:setTitleName(title) 
    registerScriptObserver(self, self.initHeadTableView, "WelfareIntegrateMainView:initHeadTableView")
    gNotifierCenter:listen("WelfareIntegrate_activity_goto", self.ActivityJump, self)
end

function WelfareIntegrateMainView:onExit()
    dump("WelfareIntegrateMainView:onExit+++")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    CCSafeNotificationCenter:call("postNotification", "MSG_REQUEST_TIP_COUNT")
    unregisterScriptObserver(self, "WelfareIntegrateMainView:initHeadTableView")
    gNotifierCenter:ignore("WelfareIntegrate_activity_goto", self.ActivityJump, self)
end

function WelfareIntegrateMainView:onCleanup()
    require("game.LiBao.MonthCard.MonthCardController").getInstance():accessOpenViewFlag(false)
end

function WelfareIntegrateMainView:onTouchBegan(x, y)
    if self.beGuide == true then
        self.ui.m_headTableView:setTouchEnabled(true)
        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_WelfareIntegrateMainNode"))
        self.beGuide = false
    end
    return true
end

function WelfareIntegrateMainView:onTouchMoved(x, y)

end

function WelfareIntegrateMainView:onTouchEnded(x, y)

end

function WelfareIntegrateMainView:getFirstShowViewCell( )
    -- dump("WelfareIntegrateMainView:getFirstShowViewCell+++")
    local cellIndex = 0
    if self.initParams and self.initParams.firstViewKey and self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.key == self.initParams.firstViewKey then 
                cellIndex = k - 1
                break
            end
        end
    end
    if cellIndex >= 4 then
        local max_offx = self.ui.m_headTableView:getViewSize().width - self.ui.m_headTableView:getContentSize().width
         self.ui.m_headTableView:setContentOffset(cc.p(math.max( -142*(cellIndex+1-3),max_offx),0))
    end
    dump(cellIndex,"cellIndex+++")
    local cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
    return cell
end

-- 活动跳转
function WelfareIntegrateMainView:ActivityJump(activityId)
    local cell = self:getGotoShowViewCell(activityId)
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function WelfareIntegrateMainView:getGotoShowViewCell(activityId)
    local cellIndex = 0
    if activityId and self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.ctrl.activityId and v.ctrl.activityId == activityId then 
                cellIndex = k - 1
                v.beSelect = false -- 重置状态 刷新界面
                break
            end
        end
    end
    if cellIndex >= 4 then
        local max_offx = self.ui.m_headTableView:getViewSize().width - self.ui.m_headTableView:getContentSize().width
        self.ui.m_headTableView:setContentOffset(cc.p(math.max( -142*(cellIndex+1-3),max_offx),0))
    end
    local cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
    return cell
end

function WelfareIntegrateMainView:initHeadTableView()
    -- local mainCtrler = Drequire("game.WelfareIntegrate.WelfareIntegrateMainController").new()
    self.curSelectIndex = nil
    if self.curLayer then
        self.curLayer:removeFromParent()
        self.curLayer = nil
    end
    local fromType = self.initParams and self.initParams.fromType or nil
    self.ctrlTbl = require("game.WelfareIntegrate.WelfareIntegrateMainController").getAvailableCtrlTbl(fromType)
    --  dump(self.ctrlTbl, " self.ctrlTbl is: ")

    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)
    local cell = self:getFirstShowViewCell()
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function WelfareIntegrateMainView:tableCellHighlight(tab, cell)
    if cell then
        cell:setTouchScaled(true)
    end
end


function WelfareIntegrateMainView:tableCellUnhighlight(tab, cell)
    if cell then
        cell:setTouchScaled(false)
    end
end

function WelfareIntegrateMainView:tableCellTouched(tab, cell)
    local curInfo = cell:getDataInfo()
    if curInfo then
        if curInfo and curInfo.beSelect then
            if curInfo.key == "integrateNewPlayerSignin" then
                -- 添加一个保护
                CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_integrateNewPlayerSignin"))
            end
            return
        end

        if FunOpenController:isUnlock(curInfo.key, true) == false then
            return
        end
    end

    if self.curSelectIndex and curInfo and self.curSelectIndex ~= curInfo.index then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    end

    if self.curSelectIndex and self.ctrlTbl[self.curSelectIndex] then
        local oldCell = tab:cellAtIndex(self.curSelectIndex - 1)
        self.ctrlTbl[self.curSelectIndex].beSelect = false
        if oldCell then
            oldCell:setSelectState(false)
        end
    end
    self.curSelectIndex = curInfo.index

    if self.curLayer then
        self.curLayer:removeFromParent()
        self.curLayer = nil
    end
    cell:setSelectState(true)
    -- 判断是否展示预告界面
    local avtivityId = curInfo.ctrl.activityId
    local isOpenPreview = self.previewCtrl:isOpenPreview(avtivityId,curInfo.ctrl)
    if isOpenPreview then
        local preParams = {
            activityId = avtivityId,
            actCtrl = curInfo.ctrl,
            viewSize = self.contentViewSize,
            viewKey = curInfo.key
        }
        self.curLayer = Drequire("game.activity.ActivityPreview.ActivityPreviewNode"):create(preParams)
    else
        curInfo.isPreview = false
        self.curLayer = curInfo.ctrl:createView(self.contentViewSize)
    end
    -- self.curLayer = curInfo.ctrl:createView(self.contentViewSize)
    if self.curLayer then
        self.ui.m_contentNode:addChild(self.curLayer)
        if self.curLayer.positionYInMainView then
            self.curLayer:setPositionY(self.curLayer.positionYInMainView)
        end
        CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_integrateNewPlayerSignin"))
    end
    if curInfo then
	    LogController:sendUserBehaviorEvent("right", 2, "daily", curInfo.key)
    end
end

function WelfareIntegrateMainView:getGuideNode(key)
    if key == "LUA_UI_integrateNewPlayerSignin" or key == "LUA_UI_integrateKingRoad" or key == "LUA_UI_integrateAdvancedRoad" then
        return self:getShowViewCellByKey(key)
    elseif key == "LUA_UI_WelfareIntegrateMainNode" then
        self.beGuide = true
        self.ui.m_headTableView:setTouchEnabled(false)
        return self.ui.m_headListNode
    elseif key == "LUA_UI_integrate_new_reward_get" or key == "LUA_UI_integrateKingRoadRewardGet" or key == "LUA_UI_integrateCastleReward" then
        if self.curLayer and self.curLayer.getGuideNode then
            local node = self.curLayer:getGuideNode(key)
            return node
        end
    elseif key == "LUA_UI_integrateNewbornCastle" then
        local function callBack()
            local cellIndex = 0
            for k,v in pairs(self.ctrlTbl) do 
                if v and "integrateNewbornCastle" == v.key then 
                    cellIndex = k - 1
                    break
                end
            end
            if cellIndex >= 4 then
                 self.ui.m_headTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
            end
            local cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
            if cell then 
                self:tableCellTouched(self.ui.m_headTableView, cell)
            end
            
		end
        
        return self:getShowViewCellByKey(key)
    elseif key == "AC_back" then
        return UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
    end
end


function WelfareIntegrateMainView:getShowViewCellByKey(key)
    local cellIndex = -1
    local cell = nil
    if self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.guideKey == key then
                cellIndex = k - 1
                break
            end
        end
    end
    dump(cellIndex, "WelfareIntegrateMainView:getShowViewCellByKey cellIndex is: ")
    local cell
    if cellIndex >= 0 then
        cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        if not cell then
            self.ui.m_headTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
            cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        end
    end
    dump(cell, "WelfareIntegrateMainView:getShowViewCellByKey cell is: ")
    return cell
end


return WelfareIntegrateMainView

