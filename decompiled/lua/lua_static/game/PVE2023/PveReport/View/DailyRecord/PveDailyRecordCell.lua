---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE日志 列表视图Cell类
---------------------------------------------------------------------------------------------
local PveDailyRecordCell = class("PveDailyRecordCell", cc.TableViewCell)
local PveUtils = Drequire('game.PVE2023.PveUtils')
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveDailyRecordCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveDailyRecordCell.ccbi",0,nil,true,{
    })
    self.m_handlers = PveReportMgr.getInstance():getDailyRecordHandler()
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveDailyRecordCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    self:createLogNode(info)
end
---------------------------------------------------------------------------------------------
-- createLogNode -- 创建日志节点
---------------------------------------------------------------------------------------------
function PveDailyRecordCell:createLogNode(logData)
    local Handlers = self.m_handlers
    local logType = atoi(logData.logType)
    if Handlers and Handlers[logType] then
        local logTxt, _, escMap = Handlers[logType](logData)
        self:createRichLabel(logTxt, escMap)
    end
end
---------------------------------------------------------------------------------------------
-- createRichLabel -- 创建富文本日志
---------------------------------------------------------------------------------------------
function PveDailyRecordCell:createRichLabel(txt, escMap)
    self.ui.m_txtRoot:removeAllChildren()
    local contentLabel
    if table.isNilOrEmpty(escMap) then
        contentLabel = IFHyperlinkText:call("create",txt,cc.size(540,0), false, false)
    else
        contentLabel = IFHyperlinkText:call("create1",txt,cc.size(540,0), escMap, false, false)
    end
    contentLabel:setAnchorPoint(ccp(0, 0.5))
    self.ui.m_txtRoot:addChild(contentLabel)
    local function onRegisterHyper(rf)
        self:onClickGoPos(rf)
    end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    contentLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end
---------------------------------------------------------------------------------------------
-- onClickGoPos -- 点击前往
---------------------------------------------------------------------------------------------
function PveDailyRecordCell:onClickGoPos(rf)
    rf = string.gsub(rf, "%(","")
    rf = string.gsub(rf, "%)","")
    local posTbl = string.split(rf,',')
    PveUtils.gotoTileAndTryOpen(posTbl[1],posTbl[2])
    PopupViewController:call("removeAllPopupView")
end
return PveDailyRecordCell