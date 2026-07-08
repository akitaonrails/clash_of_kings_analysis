-- 国库信息
local KingdomResViewLua = class("KingdomResViewLua", PopupBaseView)

function KingdomResViewLua:create(params) 
    local view = KingdomResViewLua.new()
    utils.getExtendClass( "Template_ui" ):create(view,"KingdomResViewLua.ccbi",0,nil,true,nil)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function KingdomResViewLua:initView(params)
    self.params = params

    self:setIsHDPanel(true)
    self:setTitleName(getLang("170110"))
    local node = Drequire("game.kingrights.KingdomResNode"):create({noBottom = true})
    self:addChild(node)
    
    return true
end

return KingdomResViewLua