-------------------------------------------- FactionKingdomWaringEventCell Start --------------------------------------------
local FactionKingdomWaringEventCell = class("FactionKingdomWaringEventCell", function()
    return cc.Layer:create()
end)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function FactionKingdomWaringEventCell:create(idx)
    local ret = FactionKingdomWaringEventCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomWaringEventCell.ccbi", 0, nil,true,{
		}
	)
    return ret
end

local function getSustainTimeStr(left)
    local _timeStr
    if left < 60 then
        _timeStr = getLang("112136") -- 刚刚
    elseif left < 3600 then
       local minite = math.floor(left / 60)
        _timeStr = minite..getLang("112137") --几分钟前
    elseif left < 86400 then
        local hour = math.floor(left / 3600)
        _timeStr = getLang("3200099", hour)  --3200099={0}小时前
    else
        local day = math.floor(left / 86400)
        _timeStr = getLang("3200097", day)  --3200097={0}天前
    end
    return _timeStr
end

function FactionKingdomWaringEventCell:refreshCell(info , idx)
    self.m_info = info
    if info.msgTime and not info.msgSettle then
        local curTime = getTimeStamp()
        local timeStr = getSustainTimeStr(curTime - info.msgTime)
        self.ui.m_timeLbl:setString(timeStr)
    elseif info.msgDes then
        self.ui.m_timeLbl:setString(info.msgDes)
    end
    self.ui.m_contentLbl:setString(info.msgContent)
    self.ui.m_baseNode:setPositionY(self:getCellHeight(info))
    local txtColor = info.msgSettle and cc.c3b(255, 226, 29) or cc.c3b(218, 198, 139)
    self.ui.m_timeLbl:setColor(txtColor)
    self.ui.m_contentLbl:setColor(txtColor)
end

function FactionKingdomWaringEventCell:onEnter()
end

function FactionKingdomWaringEventCell:onExit()
end

function FactionKingdomWaringEventCell:getCellHeight(info)
    if info.cellHeight == nil then
        self.ui.m_contentLbl:setString(info.msgContent)
        local size = self.ui.m_contentLbl:getContentSize()
        info.cellHeight = size.height + 5
    end
    return info.cellHeight
end

-------------------------------------------- FactionKingdomWaringEventCell End --------------------------------------------

return FactionKingdomWaringEventCell