--周年倒计时 汇总导航cell

local SevenYearCountDownActCell = class("SevenYearCountDownActCell", function()
    return CCTableViewCell:new() 
end)
function SevenYearCountDownActCell:initCell()
    
end
function SevenYearCountDownActCell:create()
    local view = SevenYearCountDownActCell.new()
    view.ctrl = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
    Drequire("game.SevenYearCountDown.SevenYearCountDownActCell_ui"):create(view, 0)
    view:initCell()
    return view
end



function SevenYearCountDownActCell:refreshCell( actId, idx )
    local xml = self.ctrl.actDataXml[actId] or {}
    self.ui.m_lbName:setString(getLang(xml.name or ""))
    local sf = CCLoadSprite:call("getSF", (xml.adPic or "" )..".png")
    self.ui.m_sprPic:setSpriteFrame(sf)
    self.ui.m_lbDesc:setString(getLang(xml.desc or ""))
end


function SevenYearCountDownActCell:onEnter()
    
end

function SevenYearCountDownActCell:onExit()
   
end



return SevenYearCountDownActCell
