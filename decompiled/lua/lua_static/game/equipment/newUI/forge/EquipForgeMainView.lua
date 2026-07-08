-- @Author: yanwei
-- @Date: 2022-12-20 16:29:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-20 16:29:51
-- 装备锻造主界面
-- 进入锻造主界面时触发脚本引导 54073581，由 functionopen 开关控制

local EquipForgeMainView = class('EquipForgeMainView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local EquipForgeCell = Drequire('game.equipment.newUI.forge.main.EquipForgeCell')

function EquipForgeMainView:create(param)
    CCLoadSprite:call("loadDynamicResourceByName", "equipmentNewUI")
    local view = EquipForgeMainView.new()
    CCBLoadFile('EquipForgeMainView', view)
    if view:initView(param) then
        return view
    end
end

function EquipForgeMainView:initView(param)
    if not self:init(true, 1) then
        return false
    end
     -- registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.control = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
    self.m_tabIdx = 1 --1战斗类 2辅助类
    if param and param.forgeId then
        local forgeData,tabIdx = self.control:checkIsShowForgeById(param.forgeId)
        if forgeData and tabIdx then
            self.m_tabIdx = tabIdx
        end
    end
    self.m_listData = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self, cellTouch = true})

    self:updateView()

    self:checkBottom()
    --101356=装备锻造
    self.m_titleTxt:setString(getLang('101356'))
    self.m_lblTab1:setString(getLang('672189'))--672189=战斗类
    self.m_lblTab2:setString(getLang('672190'))--672190=辅助类
    self.m_DMLabel:setString(getLang('10200262'))--10200262=强化转移
    self.m_smeltLabel:setString(getLang('10200312'))--10200312=熔炼炉
    self.m_stoneLabel:setString(getLang('190217'))--190217=黑曜石
    self.m_AtlasLabel:setString(getLang('221292'))--221292=图鉴
  --  LuaScriptGuideController:getInstance():addUI("EquipForge_INF_4", self.m_btnTab1)
  --  LuaScriptGuideController:getInstance():addUI("EquipForge_INF_2", self.m_btnTab2)
    LuaScriptGuideController:getInstance():addUI("Forge_Support_Equipment_tab", self.m_btnTab2)
    LuaScriptGuideController:getInstance():addUI("EquipForge_INF_1", self.m_pControlButton11stone)
    return true
end

function EquipForgeMainView:onEnter()
    registerScriptObserver(self, self.onForgeSupportEquipmentTab, "Msg_x_Forge_Support_Equipment_tab")
    if CCCommonUtilsForLua:isFunOpenByKey("equip_forge_enter_guide") then
        LuaScriptGuideController:getInstance():push("54073581")
    end
end

--[[ 引导脚本 PublishC：Msg_x_Forge_Support_Equipment_tab，模拟点击辅助类页签 ]]
function EquipForgeMainView:onForgeSupportEquipmentTab()
    self:onClickTab2()
end

function EquipForgeMainView:onExit()
    unregisterScriptObserver(self, "Msg_x_Forge_Support_Equipment_tab")
    LuaScriptGuideController:getInstance():rmUI("Forge_Support_Equipment_tab")
    LuaScriptGuideController:getInstance():rmUI("Forge_Support_Equipment_suit")
end

function EquipForgeMainView:updateView()
    --tab
    for i = 1, 2 do
        self['m_btnTab'..i]:setEnabled(i~=self.m_tabIdx)
    end
    --list
    LuaScriptGuideController:getInstance():rmUI("Forge_Support_Equipment_suit")
    self.m_listData = self.control:getForgeList(self.m_tabIdx)
    self.m_tableView:reloadData()
end

function EquipForgeMainView:checkBottom()
    -- 检查底部开关
    local nodes = {self.m_nodeStone, self.m_nodeSmelt, self.m_nodeAtlas, self.m_nodeDetailMove}

    local isDetailMove = CCCommonUtilsForLua:isFunOpenByKey("equipment_transfer_strgth") and FunOpenController:isShow("fun_enhanceTran")
    self.m_nodeDetailMove:setVisible(isDetailMove)
    local isSmelt = CCCommonUtilsForLua:isFunOpenByKey("equipment_smelt") and FunOpenController:isShow("fun_meltingFurnace")
    self.m_nodeSmelt:setVisible(isSmelt)
    local isStone = true
    if GlobalDataCtr.checkIsGreenServer() then
        isStone = CCCommonUtilsForLua:isFunOpenByKey("equipment_stone_green")
    end
    self.m_nodeStone:setVisible(isStone)
    if isStone then
        local frame = CCLoadSprite:call("loadResource", "retrofit_stone_10.png")
        if frame then
            self.m_sprStone:setSpriteFrame(frame)
        end
    end

    local count = 0
    local tbl = {}
    for i,v in ipairs(nodes) do
        local btnNode = nodes[i]
        if btnNode and btnNode:isVisible() then
            count = count+1
            tbl[count] = btnNode
        end
    end
    if GlobalDataCtr.checkIsGreenServer() and count<#nodes then
        local offset = 640/(count+1)
        local startPosX = 640*0.5-offset
        for i,node in ipairs(tbl) do
            local x = -startPosX+offset*(i-1)
            node:setPositionX(x)
        end
        return
    end

    local idx = 0
    for i,v in ipairs(nodes) do
        local btnNode = nodes[i]
        if btnNode and btnNode:isVisible() then
            local x = -210+idx*140
            btnNode:setPositionX(x)
            idx = idx+1
        end
    end
end

function EquipForgeMainView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = EquipForgeCell:create()
    end
    cell:refreshCell(self.m_listData[idx+1], idx, self.m_tabIdx)
    return cell
end

function EquipForgeMainView:numberOfCellsInTableView(tab)
    return #self.m_listData
end

function EquipForgeMainView:cellSizeForTable(tab, idx)
    return 640, 190
end

function EquipForgeMainView:tableCellTouched(tab, cell)
    if cell then
        cell:touchCell()
    end
end

function EquipForgeMainView:onClickTab1()
    self.m_tabIdx = 1
    self:updateView()
end

function EquipForgeMainView:onClickTab2()
    self.m_tabIdx = 2
    self:updateView()
end

function EquipForgeMainView:onClickDetailMove()
    -- 强化转移
    if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("115869"))   --115869=跨服战场中无法使用此功能
		return
    end
    
    local view = Drequire('game.equipment.EquipmentDetailMove.EquipmentDetailMove'):create()
    PopupViewController:addPopupInView(view)
end

function EquipForgeMainView:onClickSmelt()
    -- 熔炼炉
    if isCrossServerNow() then
		LuaController:flyHint("", "", getLang("115869"))   --115869=跨服战场中无法使用此功能
		return
    end
    
    local hasOpened = cc.UserDefault:getInstance():getBoolForKey("EquipmentSmeltView_Open", false)
    if not hasOpened then
        cc.UserDefault:getInstance():setBoolForKey("EquipmentSmeltView_Open", true)
    end
    -- 新增装备熔炼
    local view = Drequire("game.equipment.EquipmentSmelt.EquipmentSmeltView"):create()
    PopupViewController:addPopupInView(view)
end

function EquipForgeMainView:onClickStone()
    -- 黑曜石
    local view = Drequire("game.equipment.SuitStoneView_v2021"):create()
    PopupViewController:addPopupInView(view)
end

function EquipForgeMainView:onClickAtlas()
    -- 图鉴
    local view  = Drequire('game.equipment.newUI.forge.atlas.EquipAtlasMainView'):create()
    PopupViewController:addPopupInView(view)
    
end

return EquipForgeMainView