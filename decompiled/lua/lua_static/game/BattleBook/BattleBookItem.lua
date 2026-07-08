--战技书 主界面cell

local BattleBookItem = class("BattleBookMainCell", cc.Layer)
--------------------------
function BattleBookItem:create(bookUuid)
	local view = BattleBookItem.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BattleBookItem.ccbi",0,nil,false,{"onClickRename"})
	if view:initNode(bookUuid) then return view end
end

function BattleBookItem:initNode(bookUuid)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
    self:refreshItem(bookUuid)
    return true
end
function BattleBookItem:refreshItem(bookUuid)
    self.ui.m_sprArmy:setVisible(bookUuid ~= "")
    self.ui.m_pNodeWear:setVisible(bookUuid ~= "")
    if bookUuid ~= "" then
        BattleBookCtl.getInstance():setBookUI({sprBook = self.ui.m_book,sprArmy = self.ui.m_sprArmy,
        sprWear=self.ui.m_sprWear,m_pNodeWear =self.ui.m_pNodeWear },bookUuid)
    end
end

function BattleBookItem:setWearPicGrey(checkfun)

   CCCommonUtilsForLua:setSpriteGray(self.ui.m_book,checkfun())
end 
function BattleBookItem:setWearPicVisible(is)
    self.ui.m_pNodeWear:setVisible(is)
end
function BattleBookItem:onEnter(  )
   
end
function BattleBookItem:onExit(  )
   
end

return BattleBookItem
