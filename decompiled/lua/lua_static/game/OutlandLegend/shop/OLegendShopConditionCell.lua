local OLegendShopConditionCell = class("OLegendShopConditionCell",
    function()
        return cc.Layer:create()
    end
)
OLegendShopConditionCell.__index = OLegendShopConditionCell
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendShopConditionCell:create(data)
    local ret = OLegendShopConditionCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"OLegendShopConditionCell.ccbi",0,nil,true,{"onClickGo"})
	if ret:initView(data) then
		return ret
    end
    return nil
end

function OLegendShopConditionCell:initView(data)
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
    OL_Controller:loadEnemyRes()
    return true
end

function OLegendShopConditionCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    local model = OLegendItemController:getInstance():getItemModle()

    local desc = ""
    local okState = false
    local curNum = 0
    local targetNum = 0
    local value = data.value
    local iconStr = ""
    local showPro = true
    local showLine = false
    if data.showType == 1 then -- condition
        local cfg = OL_MapController:getMapModule():getMapUnlockConfigById(value.id)
        self.data.cfg = cfg
        if cfg.type == "1" then
            local itemId = cfg.key
            curNum = OLegendItemController:getInstance():getItemModle():getItemCountById(itemId)
            targetNum = atoi(cfg.num)
            okState = curNum>=targetNum
            local config = model:getItemConfig(itemId)
            iconStr = config.icon
            desc = getLang(config.name)
            local tbl = {itemId = itemId, type = getRewardType(itemId), num = 0}
            LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconNode, 30, nil, nil, nil, true)
        elseif cfg.type == "2" then
            local taskData = OL_ChapterController:getChapterSubtaskCfgById(cfg.key) 
            iconStr = taskData.icon
            targetNum = atoi(taskData.num)
            desc = getLang(cfg.unlock_desc)
            okState = value.okState
        elseif cfg.type == "3" then
            local taskGroupData = OL_ChapterController:getChapterGroupCfgById(cfg.key) 
            iconStr = taskGroupData.icon
            desc = getLang(cfg.unlock_desc)
            okState = value.okState
        end
        showPro = cfg.type == "1"
        showLine = cfg.type ~= "1"
    elseif data.showType == 2 then -- cost
        local itemId = value[1]
        local config = model:getItemConfig(itemId)
        curNum = model:getItemCountById(itemId)
        targetNum = atoi(value[2])
        iconStr = config.icon
        desc = getLang(config.name)
        okState = curNum>=targetNum
        local tbl = {itemId = itemId, type = getRewardType(itemId), num = 0}
        LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_iconNode, 30, nil, nil, nil, true)
    end
    self.ui.m_lblPro:setColor(okState and cc.c3b(255,255,255) or cc.c3b(255,0,0))
    self.ui.m_yesSpr:setVisible(okState)
    self.ui.m_lblDesc:setString(desc)
    self.ui.m_lblPro:setString(curNum.."/"..targetNum)
    self.ui.m_lblPro:setVisible(showPro)
    if showLine then
        local desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 18, cc.size(0,0))
        local descWidth = desLabel:getContentSize().width
        if descWidth >= 300 then
            descWidth = 300
        end
		self.ui.m_lineSpr:setContentSize(cc.size(descWidth,8))
		self.ui.m_lineSpr:setColor(cc.c3b(236,220,170))
    end   
    local iconFrame = CCLoadSprite:call("getSF", iconStr .. ".png")
    if iconFrame then
        self.ui.m_iconSpr:setSpriteFrame(iconFrame)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_iconSpr, 35, true)
    self.ui.m_iconSpr:setVisible(iconFrame~=nil and showLine) 
    self.ui.m_lineSpr:setVisible(showLine)
    self.ui.m_iconNode:setVisible(not showLine)
    self.ui.m_btnGo:setVisible(showLine)
end

function OLegendShopConditionCell:onClickGo()
    gNotifierCenter:trigger("OLEGEND_UNLOCK_CONDITION_GO", self.data)
end

return OLegendShopConditionCell
