-- cok 文化狂欢节 汇总导航cell

local CulturalCarnivalActCell = class("CulturalCarnivalActCell", function()
    return CCTableViewCell:new() 
end)

function CulturalCarnivalActCell:create()
    local view = CulturalCarnivalActCell.new()
    view.ctrl = require("game.CulturalCarnival.CulturalCarnivalCtl").getInstance()
    Drequire("game.CulturalCarnival.CulturalCarnivalActCell_ui"):create(view, 0)
    return view
end

function CulturalCarnivalActCell:refreshCell( info, idx )
    self.ui.m_lbName:setString(getLang(info.name or ""))
    local sf = CCLoadSprite:call("getSF", (info.adPic or "" )..".png")
    self.ui.m_sprPic:setSpriteFrame(sf)
    self.ui.m_lbDesc:setString(getLang(info.desc or ""))
end

return CulturalCarnivalActCell