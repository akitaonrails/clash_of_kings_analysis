local OLegendReportController = class("OLegendReportController")
local _instance = nil

function OLegendReportController.getInstance()
    if _instance == nil then
        _instance = OLegendReportController.new()
    end
    return _instance
end

OLegendReportController.tabType = {
	Log = 1,
    Collect = 2,
}

OLegendReportController.logType = {
	Fight				= "1", -- 战斗
    MovePoint			= "2", -- 移动
	Shop				= "3", -- 购买
    Use                 = "4", -- 使用
    Game                = "5", -- 玩法
}

function OLegendReportController:ctor()
end

-- 日志展示配置
function OLegendReportController:getReportCfg()
    if not self.m_report_cfg then
        self.m_report_cfg = {}
        local xmlData = luaXmlController:getGroupByKey('luaxml_outland_log')
        for _, v in pairs(xmlData) do
            local str = v.report_type
            if not string.isNilOrEmpty(v.type) then
                str = string.format("%s_%s",str,v.type)
            end
            if not self.m_report_cfg[str] then
                self.m_report_cfg[str] = {}
            end
            self.m_report_cfg[str][v.trigger_type] = v
        end
    end
    return self.m_report_cfg
end

function OLegendReportController:getReportCfgByType(reportType,gameType,triggerType)
    self:getReportCfg()
    local str = tostring(reportType)
    if gameType ~= nil then
        str = string.format("%s_%s",str,tostring(gameType))
    end
    local cfg = self.m_report_cfg[str] and self.m_report_cfg[str][tostring(triggerType)] or {}
    return cfg 
end

-- 图鉴配置
function OLegendReportController:getTjCollectsCfg()
    if not self.m_tjCollects_cfg then
        local xmlData = luaXmlController:getGroupByKey('luaxml_outland_collects')
        local cloneData = luaXmlController:getCloneLuaXml(xmlData)
        self.m_tjCollects_cfg = cloneData
    end
    return self.m_tjCollects_cfg
end

function OLegendReportController:getTjCollectCfgById(id)
    if string.isNilOrEmpty(id) then
        return nil
    end
    self:getTjCollectsCfg()
    return self.m_tjCollects_cfg[id]
end

function OLegendReportController:getMonsterEffCfg()
    if not self.m_monsterEffect_cfg then
        self.m_monsterEffect_cfg = {}
        local xmlData = luaXmlController:getGroupByKey('luaxml_outland_type')
        for _, v in pairs(xmlData) do
            self.m_monsterEffect_cfg[v.type] = v
        end
    end
    return self.m_monsterEffect_cfg
end

function OLegendReportController:getMonsterEffCfgByType(eType)
    self:getMonsterEffCfg()
    return self.m_monsterEffect_cfg[eType]
end

function OLegendReportController:praseCollectInfo(tbl)
    self.m_m_tjList = {}
    for _, value in ipairs(tbl.list) do
        local collectList = {}
        local progressNum = 0
        value.targetNum = #value.collectList
        for _, v1 in ipairs(value.collectList) do
            collectList[v1.collectId] = v1
            if v1.collectState == "1" then
                progressNum = progressNum + 1 
            end
        end
        value.progress = progressNum
        value.collectList = collectList
        self.m_m_tjList[value.id] = value
    end
end

function OLegendReportController:getTjCollectDataById(collectid)
    if not self.m_m_tjList or string.isNilOrEmpty(collectid) then
        return nil
    end
    return self.m_m_tjList[collectid]
end

function OLegendReportController:openReportView(params)
    local view = Drequire("game.OutlandLegend.report.OLegendReportView"):create(params)
    PopupViewController:addPopupView(view)
end

function OLegendReportController:updateTjCollectReceive(tbl)
    local collectid = tbl.infoDic.id
    local collectData = self:getTjCollectDataById(collectid)
    collectData.receives = "2"
end

function OLegendReportController:getTjRedPtCount()
    local count = 0
	local cfg = self:getTjCollectsCfg()
	local data = {}
	for _, v in pairs(cfg) do
        local cData = self:getTjCollectDataById(v.id) or {}
        if cData.receives == "1" then
			count = count + 1
		end
	end
    return count
end

function OLegendReportController:reqGetTjCollectInfo()
    utils.requestServer('outland.report.tujian.info', nil, nil, function (tbl)
        self:praseCollectInfo(tbl)
        gNotifierCenter:trigger("outlandLegend_collectInfo", tbl)
        require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance():syncData("outland.report.tujian.info", tbl)
        gNotifierCenter:trigger("outlandLegend_refreshTjRed")
    end)
end

function OLegendReportController:reqGetTjCollectReward(id)
    local params = {{"id", CCString:create(id)}}
    utils.requestServer('outland.report.tujian.reward', params, nil, function (tbl)
        self:updateTjCollectReceive(tbl)
        if not table.isNilOrEmpty(tbl.reward) then
            createTableFlyReward(tbl.reward)
        end
        gNotifierCenter:trigger("outlandLegend_tjCollectReward", tbl)
        require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance():_checkActHasRedDots('_oleRdTj', "outlandLegend_refreshTjRed")
    end)
end

function OLegendReportController:reqLog(page)
    local params = {{"page", CCInteger:create(page)}}
    utils.requestServer('outland.report.allLog', params, nil, function (tbl)
        gNotifierCenter:trigger("outlandLegend_allLog", tbl)
	end)
end

return OLegendReportController
