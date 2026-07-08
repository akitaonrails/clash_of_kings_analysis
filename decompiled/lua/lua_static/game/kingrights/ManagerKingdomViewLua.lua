-- 王国管理
local ManagerKingdomViewLua = class("ManagerKingdomViewLua", function() return PopupBaseView:create() end)
ManagerKingdomViewLua.__index = ManagerKingdomViewLua

function ManagerKingdomViewLua:create(params) 
    local view = ManagerKingdomViewLua.new()
    utils.getExtendClass( "Template_ui" ):create(view,"ManagerKingdomViewLua.ccbi",0,nil,true,nil)
    if view:initView(params) == false then
        return nil
    end
    return view
end

function ManagerKingdomViewLua:initView(params)
    self.params = params

    self:setIsHDPanel(true)
    
    self.m_beKing = GlobalData:call("getPlayerInfo"):getProperty("officer") == KINGDOM_KING_ID
    local tId = self.m_beKing and "110066" or "110021"
    self:setTitleName(getLang(tId))
    local node = Drequire("game.kingrights.ManagerKingdomNode"):create({noBottom = true})
    self:addChild(node)

    return true
end

return ManagerKingdomViewLua