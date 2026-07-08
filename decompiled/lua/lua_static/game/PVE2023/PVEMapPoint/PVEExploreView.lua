--pve弹出
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEExploreView = class("PVEExploreView",
    function ( )
        return PopupBaseView:create()
    end)

PVEExploreView.__index = PVEExploreView
function PVEExploreView:create(index,config)
    local view = PVEExploreView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PVEExploreView.ccbi",0,nil,true,{"onClickBtnExplore"})
    if view:initView(index,config) then
       return view
    end
end

function PVEExploreView:initView(index,config)
    registerTouchHandler(self)
    self.index = index
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn1,getLang("52630366"))--探索
    
    self.ui.m_lbTili:setString("x1")
    self.ui.m_lbTitle:setString(getLang(config.name))
     --描述
     self.ui.m_lbDesc:setString("lv"..config.level .."\n".. getLang(config.desc))
    --小游戏图片
    local pngName =  (config.icon or "")..".png"
    self.ui.m_nodePic:removeAllChildren()
    local pic =  CCLoadSprite:call("createSprite",pngName)
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 200, true)
    self.ui.m_nodePic:addChild(pic )

    return true
end


--前往
function PVEExploreView:onClickBtnExplore()
    local instance = PVEMapController:call("getInstance")
    instance:call("reqMyMarchCommand", self.index, PVEMapConst.MarchType.PVE_WORLD_EXPLORE)
    PopupViewController:call("removePopupView", self)
end
function PVEExploreView:onEnter()
     
   
end
function PVEExploreView:onExit( ... )
	-- body
	
    
end

function PVEExploreView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function PVEExploreView:onTouchMoved(x, y)

end

function PVEExploreView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end

return PVEExploreView