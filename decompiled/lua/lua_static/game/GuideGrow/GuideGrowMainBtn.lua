
--新手引导变强功能 一级功能按钮
local GuideGrowCtl = require("game.GuideGrow.GuideGrowCtl").getInstance()
local GuideGrowMainBtn = class("GuideGrowMainBtn", function()
    return CCTableViewCell:new() 
end)

function GuideGrowMainBtn:create()
    local view = GuideGrowMainBtn.new()
    utils.getExtendClass( "Template_ui" ):create(view,"GuideGrowMainBtn.ccbi",1,nil,true,{})
    return view
end


function GuideGrowMainBtn:refreshCell( config ,idx)
   local all = #GuideGrowCtl:getGuideGrowMainConfig()
   self.ui.m_lbTitle:setString(getLang(config.name))
   self:setSelect(config.isSelect)
   local red = GuideGrowCtl:getMainRed(config.include)
   self.ui.m_sprRed:setVisible(red > 0)
   self.ui.m_divideLine:setVisible(idx+1 < all)
--    local color = config.isSelect and cc.c3b(243,199,119) or cc.c3b(137,137,137)
--    self.ui.m_lbTitle:setColor(color)
end
function GuideGrowMainBtn:setSelect(is)
    self.ui.m_sprSelect:setVisible(is)
end
function GuideGrowMainBtn:onEnter()
    
end

function GuideGrowMainBtn:onExit()
   
end



return GuideGrowMainBtn
