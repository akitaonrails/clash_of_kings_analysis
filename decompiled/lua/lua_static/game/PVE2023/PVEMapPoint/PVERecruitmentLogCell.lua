
--码头航海贸易 cell
local PVERecruitmentLogCell = class('PVERecruitmentLogCell', cc.TableViewCell)
local SeaTradeCtl = require('game.SeaTrade.SeaTradeCtl'):getInstance()
local SHIPSTATE = SeaTradeCtl.SHIPSTATE
function PVERecruitmentLogCell:create()
    local cell = PVERecruitmentLogCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"PVERecruitmentLogCell.ccbi",0,nil,true,{})
    return cell
end
function PVERecruitmentLogCell:refreshCell(info, idx)
    local user = info.u_info
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", user.uid, user.pic, nil, user.picVer, 60)
    self.ui.m_nodeHead:removeAllChildren()
    self.ui.m_nodeHead:addChild(headIcon)
    local log = string.split(info.log,";")
    self.ui.m_lbDesc:setString(getLang("52630545",log[2],log[4]))
    local time = tonumber(log[3])
    local timeStr = os.date("%Y-%m-%d %H:%M:%S",time/1000)
    self.ui.m_lbTime:setString(timeStr)
end

function PVERecruitmentLogCell:onEnter()
    
end

function PVERecruitmentLogCell:onExit()
  
end

return PVERecruitmentLogCell