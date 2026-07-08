--pve兑换模块
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local MODULE_NUM = 9
local OFFSET_ARR = {80, 80, 60, 80, 120, 240, 120, 120, 270}
local EXCHANGE_STATE = {
    PRE = 0,
    CUR = 1,
    OVER = 2
}
local PVEBuildExchangeView = class("PVEBuildExchangeView", function()
    return cc.Node:create()
end)

function PVEBuildExchangeView:create(params)
    local view = PVEBuildExchangeView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildExchangeView:initNode(params)
    self.model = params.model
    self.parent = params.parent
    self.cityIndex = params.cityIndex
    self.buildModuleId = self.model.buildData.buildModuleId
    self.viewBtnNames = self.model:getViewBtnNames(self.buildModuleId)
    self.viewStateBtnNames = self.model:getViewStateBtnNames(self.buildModuleId)
    local buildConfig = self.model.buildConfig
    local moduleConfig = self.model.moduleConfig
    self.max_user = buildConfig.max_user
    self.buildConfig = buildConfig
    self.unit_consume_time = atoi(moduleConfig.unit_consume_time)
    self.exchanges = self.model.exchanges
    self.exchangeInfos = self.model.exchangeInfos
    self.showType = 0
    self.selectedIndex = 0
    self.state = EXCHANGE_STATE.PRE
    self:refreshUI()
    return true
end

function PVEBuildExchangeView:refreshUI()
    for k=1, MODULE_NUM do
        self.ui["m_lbTili" .. k]:setString("X1")
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. k], getLang(self.viewBtnNames[1]))

        if self.ui["m_btnCheck" .. k] ~= nil then
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnCheck" .. k], getLang("164006"))
        end
    end
    self:isTiliVisible(false)
    self:isTimeVisible(false)
    self:isBtnVisible(false)

    if self.unit_consume_time > 0 then -- 挂机建筑
        if atoi(self.max_user) > 0 then
            if self.exchangeInfos and self.model:getSelfEndTime() > 0 then -- 自己正在挂机
                self:setNode7View()
            else -- 未挂机
                if self.exchanges and #self.exchanges > 1 then -- 多选一
                    self:setNode9View() 
                else
                    self:setNode6View() 
                end
            end
        else
            if self.exchanges and #self.exchanges > 1 then -- 多选一
                self:setNode3View()
                -- self.ui.m_node8:setVisible(true)
            else
                self:setNode1View()
            end
        end

    else -- 立即兑换
        if self.exchanges and #self.exchanges > 1 then -- 多选一
            self:setNode4View()
            -- self.ui.m_node5:setVisible(true)
        else
            self:setNode2View()
        end
    end
end

function PVEBuildExchangeView:setNode1View()
    self.ui.m_node1:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[1])
    self.showType = 1
    local items1 = self:getRewardArr()
	for i=1,4 do
        local info = items1[i]
        self.ui["m_res"..i]:setVisible(info ~= nil)
        if info then
           local itemData = {
               type = 0,
               itemId = info.itemId,
               num = 0,
           }
           LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodeItem"..i], 40, nil, nil, nil, true)
           local count = 0
           self.ui["m_lbRes"..i]:setString( count.."/"..getToolCount(info.itemId))
       end
   end
   self.ui.m_lbl1_1:setString(getLang("52631078"))
   local items2 = self:getRewardArr()
   PVEMapBuildCtl:addItemNode(self.ui.m_node1Item1, items2, 0)
   PVEMapBuildCtl:addTimeSpr(self.ui.m_node1Item2)
   self.ui.m_lbl1_2:setString(CC_SECTOA(self.unit_consume_time))
end

function PVEBuildExchangeView:setNode2View()
    self.ui.m_node2:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[2])
    self.showType = 2
	self.ui.m_lbl2_1:setString(getLang("52631077"))
    self.ui.m_lbl2_2:setString(getLang("52631078"))
    local items1 = self:getConsumeArr()
    local items2 = self:getRewardArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_node2Item1, items1, 1)
    PVEMapBuildCtl:addItemNode(self.ui.m_node2Item2, items2, 0)
end

function PVEBuildExchangeView:setNode3View()
    self.ui.m_node3:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[3])
    self.showType = 3
	self.ui.m_lbl3_1:setString(getLang("52631079"))
    self.ui.m_lbl3_2:setString(CC_SECTOA(self.unit_consume_time))
    PVEMapBuildCtl:addTimeSpr(self.ui.m_node3Item1)
    self.ui.m_btnExchange3:setEnabled(false)
end

function PVEBuildExchangeView:setNode4View()
    self.ui.m_node4:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[4])
    self.showType = 4
	self.ui.m_lbl4_1:setString(getLang("52631083"))
    self.ui.m_btnExchange4:setEnabled(false)
end

function PVEBuildExchangeView:setNode5View()
    self.ui.m_node5:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[5])
    self.showType = 5
	self.ui.m_lbl5_1:setString(getLang("52631077"))
    self.ui.m_lbl5_2:setString(getLang("52631078"))
    local items1 = self:getConsumeArr()
    local items2 = self:getRewardArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_node5Item1, items1, 1)
    PVEMapBuildCtl:addItemNode(self.ui.m_node5Item2, items2, 0)
end

function PVEBuildExchangeView:setNode6View()
    self.ui.m_node6:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[6])
    self.showType = 6
	self.ui.m_lbl6_1:setString(string.format("%s(%d/%d)", getLang("52631085"), #self.exchangeInfos, self.max_user))
    self.ui.m_lbl6_2:setString(getLang("52631077"))
    self.ui.m_lbl6_3:setString(getLang("52631078"))
    local items1 = self:getConsumeArr()
    local items2 = self:getRewardArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_node6Item1, items1, 1)
    PVEMapBuildCtl:addItemNode(self.ui.m_node6Item2, items2, 0)
    PVEMapBuildCtl:addTimeSpr(self.ui.m_node6Item3)
    self.ui:setTableViewDataSource("m_headList6", self:getMemberList())
end

function PVEBuildExchangeView:setNode7View()
    self.showType = 7
    self.parent:fitViewHeight(OFFSET_ARR[7])
    self.ui.m_node7:setVisible(true)
	self.ui.m_lbl7_1:setString(string.format("%s(%d/%d)", getLang("52631085"), #self.exchangeInfos, self.max_user))
    self.ui.m_lbl7_2:setString(getLang("52631078"))
    local items2 = self:getRewardArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_node7Item1, items2, 0)
    PVEMapBuildCtl:addTimeSpr(self.ui.m_node7Item2)
    self.ui:setTableViewDataSource("m_headList7", self:getMemberList())
end

function PVEBuildExchangeView:setNode8View()
    self.ui.m_node8:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[8])
    self.showType = 8
	self.ui.m_lbl8_1:setString(getLang("52631077"))
    self.ui.m_lbl8_2:setString(getLang("52631078"))
    local items1 = self:getConsumeArr()
    local items2 = self:getRewardArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_node8Item1, items1, 1)
    PVEMapBuildCtl:addItemNode(self.ui.m_node8Item2, items2, 0)
    PVEMapBuildCtl:addTimeSpr(self.ui.m_node8Item3)
end

function PVEBuildExchangeView:setNode9View()
    self.ui.m_node9:setVisible(true)
    self.parent:fitViewHeight(OFFSET_ARR[9])
    self.showType = 9
	self.ui.m_lbl9_1:setString(string.format("%s(%d/%d)", getLang("52631085"), #self.exchangeInfos, self.max_user))
    if self.selectedIndex == 0 then -- 未选择
        self.ui.m_btnExchange9:setEnabled(false)
        self.ui.m_lbl9_2:setString(getLang("52631079"))
        self.ui.m_node9Sub3:setVisible(false)
        self.ui.m_btnCheck9:setVisible(true)
        self.ui.m_lbl9_4:setVisible(false)
        self.ui.m_node9Item3:setVisible(false)
    else
        self.ui.m_lbl9_2:setString(getLang("52631077"))
        self.ui.m_lbl9_3:setString(getLang("52631078"))
        local items1 = self:getConsumeArr()
        local items2 = self:getRewardArr()
        PVEMapBuildCtl:addItemNode(self.ui.m_node9Item1, items1, 1)
        PVEMapBuildCtl:addItemNode(self.ui.m_node9Item2, items2, 0)
        PVEMapBuildCtl:addTimeSpr(self.ui.m_node9Item3)
        self.ui.m_node9Sub3:setVisible(true)
        self.ui.m_btnExchange9:setEnabled(true)
        self.ui.m_lbl9_4:setVisible(true)
        local isEffectActive = PVEDataCtl:isEffectActiveInBuild(6816, self.buildConfig.type)
        local consumeTime = 0
        if isEffectActive then
            consumeTime = math.floor(self.unit_consume_time / (1+PVEDataCtl:getEffectValueByNum(6816)/100))
        else
            consumeTime = self.unit_consume_time
        end
        self.ui.m_lbl9_4:setString(CC_SECTOA(consumeTime))
        self.ui.m_node9Item3:setVisible(true)
    end
    self.ui:setTableViewDataSource("m_headList9", self:getMemberList())
end

function PVEBuildExchangeView:onClickExchange()
    if self.state == EXCHANGE_STATE.PRE then
        self:reqExchange()
    elseif self.state == EXCHANGE_STATE.CUR then
        local function confirmFunc()
            self:reqStopExchange()
        end
        YesNoDialog:call("show", getLang("52631089"), cc.CallFunc:create(confirmFunc))
    else
        self:reqStopExchange()
    end
end

function PVEBuildExchangeView:onClickCheck(pSender)
    if utils.delayClickBtn(pSender) then
        return
    end
	self:openSubView()
end

function PVEBuildExchangeView:reqExchange()
    PVEMapBuildCtl:reqExchange(self.cityIndex, self.model.exchangeConfigId)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildExchangeView:reqStopExchange()
    PVEMapBuildCtl:reqStopExchange(self.cityIndex)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildExchangeView:openSubView()
    local v_sz = self.ui.m_viewLayer:getContentSize()
    local data = self.model:getMultiExchangeData()
    local content_node = Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeSubView"):create(data, v_sz, self.parent, self.buildConfig.name)
    self.ui.m_viewLayer:addChild(content_node)
    self.parent:isOpenSubView(true)
end

function PVEBuildExchangeView:updateView(index)
    self.selectedIndex = index
    self.model:updateData(index)
    if self.showType == 4 
    or self.showType == 5 then
        self.ui.m_node4:setVisible(false)
        self.ui.m_node5:setVisible(true)
        self:setNode5View()
    elseif self.showType == 3 
        or self.showType == 8 then
        self.ui.m_node3:setVisible(false)
        self.ui.m_node8:setVisible(true)
        self:setNode8View()
    elseif self.showType == 9 then
        self:setNode9View()
    end
end

function PVEBuildExchangeView:getConsumeArr()
    return self.model:getConsumeArr()
end

function PVEBuildExchangeView:getRewardArr()
    return self.model:getRewardArr()
end

function PVEBuildExchangeView:getMemberList()
    return self.model:getMemberList()
end

function PVEBuildExchangeView:updateTime()
	local now = LuaController:call("getWorldTime")
    local selfEndTime = self.model:getSelfEndTime()
    local leftTime = selfEndTime/1000 - now 
    if leftTime > 0 then
        self:isTimeVisible(true)
        self.ui.m_lbl6_4:setString(CC_SECTOA(leftTime))
        self.ui.m_lbl7_3:setString(CC_SECTOA(leftTime))
        self.ui.m_lbl8_3:setString(CC_SECTOA(leftTime))
        self:isTiliVisible(false)
        self.state = EXCHANGE_STATE.CUR
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 6], getLang(self.viewStateBtnNames[1]))
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 7], getLang(self.viewStateBtnNames[1]))
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 8], getLang(self.viewStateBtnNames[1]))
    else
        if selfEndTime > 0 then
            self.state = EXCHANGE_STATE.OVER
            self:isTiliVisible(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 6], getLang("52095535"))
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 7], getLang("52095535"))
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnExchange" .. 8], getLang("52095535"))
        else
            self:isTiliVisible(true)
            self.state = EXCHANGE_STATE.PRE
        end
        self:isTimeVisible(false)
    end
    self:isBtnVisible(true)
end

function PVEBuildExchangeView:isTiliVisible(isVisible)
    self.ui.m_nodeTili6:setVisible(isVisible)
    self.ui.m_nodeTili7:setVisible(isVisible)
    self.ui.m_nodeTili8:setVisible(isVisible)
    self.ui.m_nodeTili9:setVisible(isVisible)
end

function PVEBuildExchangeView:isTimeVisible(isVisible)
    self.ui.m_node6Item3:setVisible(isVisible)
    self.ui.m_node7Item2:setVisible(isVisible)
    self.ui.m_node8Item3:setVisible(isVisible)
    self.ui.m_lbl6_4:setVisible(isVisible)
    self.ui.m_lbl7_3:setVisible(isVisible)
    self.ui.m_lbl8_3:setVisible(isVisible)
end

function PVEBuildExchangeView:isBtnVisible(isVisible)
    self.ui.m_btnExchange6:setVisible(isVisible)
    self.ui.m_btnExchange7:setVisible(isVisible)
    self.ui.m_btnExchange8:setVisible(isVisible)
    self.ui.m_btnExchange9:setVisible(isVisible)
end

function PVEBuildExchangeView:onEnter()
    gNotifierCenter:listen("PVEBuildExchangeView:updateView", self.updateView, self)
    self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    self:updateTime()
end

function PVEBuildExchangeView:onExit()
    gNotifierCenter:ignoreScope(self)
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
end

return PVEBuildExchangeView
