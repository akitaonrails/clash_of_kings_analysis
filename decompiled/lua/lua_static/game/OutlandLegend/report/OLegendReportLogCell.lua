--老国王日志cell
local OLegendReportLogCell =
    class(
    "OLegendReportLogCell",
    function()
        return cc.Layer:create()
    end
)
OLegendReportLogCell.__index = OLegendReportLogCell
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()
local OL_MapController = require("game.OutlandLegend.map.OLegendMapController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()

function OLegendReportLogCell:create(data)
    local ret = OLegendReportLogCell.new()
    utils.getExtendClass("Template_ui"):create(ret, "OLegendReportLogCell.ccbi", 0, nil, true)
    if ret:initView(data) then
        return ret
    end
    return nil
end

function OLegendReportLogCell:initView(data)
    return true
end

function OLegendReportLogCell:refreshCell(data, idx)
    self.data = data
    self.idx = idx
    self.mapModule = OL_MapController:getMapModule()
    local logType = OLegendReportController.logType

    local detailsData = data.details
    local titleStr = ""
    local pintIconStr = ""
    if not string.isNilOrEmpty(detailsData.pointId) then
        local mapData = self.mapModule:getMapPointConfigById(detailsData.pointId)
        titleStr = getLang(mapData.area_name)
        pintIconStr = mapData.area_icon .. ".png"
    end
    self.ui.m_lbName:setString(titleStr)
    local timeStr = getDateTime(data.time, "%Y-%m-%d %H:%M:%S")
    self.ui.m_lbTime:setString(timeStr)
    local isFightLog = data.type == logType.Fight
    local isFightLose = detailsData.triggerType == 1 or detailsData.triggerType == 4
    local showReward = not table.isNilOrEmpty(data.rewardArray)
    self.ui.m_infoReward:setVisible(showReward)
    if showReward then
        self.ui.m_lbReward:setString(getLang("672463"))
        self:refreshRewardView()
        local isLose = isFightLog and isFightLose
        self.ui.m_loseRBg:setVisible(isLose)
        self.ui.m_winRBg:setVisible(not isLose)
        local lbRewardColor = isLose and cc.c3b(165, 164, 160) or cc.c3b(184, 172, 132)
        self.ui.m_lbReward:setColor(lbRewardColor)
    end

    local lbColor = cc.c3b(251, 235, 187)
    local desc = data.desc
    local iconMax = 63
    local iconStr = ""
    local typeIcon = ""
    if data.type == logType.Fight then
        lbColor = (isFightLog and isFightLose) and cc.c3b(195, 195, 195) or cc.c3b(251, 235, 187)
        self.ui.m_lbTime:setColor(lbColor)
        self.ui.m_winSpr:setVisible(not isFightLose)
        self.ui.m_loseSpr:setVisible(isFightLose)
        local monsterCfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(detailsData.enemy)
        typeIcon = monsterCfg.icon

        local monsterData = OL_Controller:getMonsterDataById(detailsData.enemy)
        local winNum = monsterData and atoi(monsterData.victoryCount) or 0
        typeIcon = winNum > 0 and typeIcon or "icon_oLegend_enemy_default"
    elseif data.type == logType.Shop then
        typeIcon = OLegendItemController:getInstance():getItemModle():getExchangeIconById(detailsData.shop)
    elseif data.type == logType.Use then
        local itemid = detailsData.itemId
        local goodCfg = OLegendItemController:getInstance():getItemModle():getItemConfig(itemid)
        typeIcon = goodCfg.icon or ""
        if not (cfg and cfg.icon) then
            local typeIconSpr = CCLoadSprite:call("createSprite", typeIcon .. ".png")
            iconMax = typeIconSpr and 50 or iconMax
        end
    elseif data.type == logType.Game then
    end
    self.ui.m_lbName:setColor(lbColor)
    local cfg = OLegendReportController:getReportCfgByType(data.type, detailsData.type, detailsData.triggerType)
    iconStr = cfg and cfg.icon or typeIcon
    iconStr = iconStr .. ".png"
    local bannerFrame = utils.getSafeSpriteFrame(iconStr, pintIconStr)
    if bannerFrame then
        self.ui.m_icon:setSpriteFrame(bannerFrame)
    end
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_icon, iconMax, true)

    local desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 18, cc.size(465, 0))
    local descHeight = desLabel:getContentSize().height
    self.ui.m_lbDesNode:removeAllChildren()
    if descHeight <= 100 then
        descHeight = 100
    end
    self.ui.m_lbDesNode:setContentSize(cc.size(465, descHeight))
    if not string.isNilOrEmpty(desc) then
        local ContentLabel = IFHyperlinkText:call("create", desc, cc.size(465, 0), false, false)
        if ContentLabel then
            ContentLabel:setAnchorPoint(cc.p(0, 1))
            ContentLabel:setPositionY(descHeight)
            self.ui.m_lbDesNode:addChild(ContentLabel)
        end
    end

    local bgHeight = 200
    bgHeight = descHeight >= 100 and (descHeight + 100) or bgHeight
    if showReward and descHeight >= 100 then
        bgHeight = descHeight + 250
    end
    local cSize = cc.size(594, bgHeight)
    self.ui.m_cellBGWin:setContentSize(cSize)
    self.ui.m_cellBGLose:setContentSize(cSize)
    self.ui.m_cellBG:setContentSize(cSize)
    self.ui.m_cellBGLose:setVisible(isFightLog and isFightLose and bgHeight > 200)
    self.ui.m_cellBGWin:setVisible(isFightLog and not isFightLose and bgHeight > 200)
    self.ui.m_cellBGLose1:setVisible(isFightLog and isFightLose and bgHeight <= 200)
    self.ui.m_cellBGWin1:setVisible(isFightLog and not isFightLose and bgHeight <= 200)
    self.ui.m_cellBG:setVisible(not isFightLog)
    self.ui.m_info:setPositionY(bgHeight - 40)
    self.ui.m_resultclipNode:setVisible(isFightLog)
    self.ui.m_resultclipNode:setPositionY(bgHeight - 10)
end

function OLegendReportLogCell:refreshRewardView()
    self.m_rewards = self.data.rewardArray
    self.ui.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 100
    if width > 500 then
        width = 500
    end
    local tn =
        utils.getMultiRewardNode(
        self.m_rewards,
        {
            width,
            "icon_kuang.png",
            80,
            100,
            0.8,
            {cc.c3b(255, 255, 255), 18},
            5
        }
    )
    tn:setTouchEnabled(width > 500)
    self.ui.m_layerReward:addChild(tn)
    self.ui.m_layerReward:setContentSize(cc.size(width, 95))
end

return OLegendReportLogCell
