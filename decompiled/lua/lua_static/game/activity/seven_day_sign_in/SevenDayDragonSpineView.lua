--战技书 出征 选择阵法 战技书
local Utils = Drequire('game.formationTrain.utils.Utils')
local SevenDayDragonSpineView = class('SevenDayDragonSpineView', function ( )
    return PopupBaseView:create()
end)
local SevenDaySignInCtl = require("game.activity.seven_day_sign_in.SevenDaySignInCtl")

function SevenDayDragonSpineView:create()
    local view = SevenDayDragonSpineView.new()
     CCLoadSprite:call("loadDynamicResourceByName", "avatar_world_bg")
    Drequire("game.activity.seven_day_sign_in.SevenDayDragonSpineView_ui"):create(view,0)
    if view:initView(bookUuid,dict,heroId) then
        return view
    end
end

function SevenDayDragonSpineView:initView()
	self:registerTouchFuncs()
    local itemId = SevenDaySignInCtl:getShowItemId()
    local itemName = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
	self.ui.m_titleLabel:setString(itemName)
	self:addDragonAni()
    return true
end


function SevenDayDragonSpineView:addDragonAni()
      self.ui.m_pNodeSpine:removeAllChildren()
      local avatar_world_bg = CCLoadSprite:call("createSprite", "avatar_world_bg.png")
      self.ui.m_pClippingRectangleNode3:addChild(avatar_world_bg)
      avatar_world_bg:setPosition(ccp(200, 100))
    -- local aniObj = Drequire("game.avatar.AvatarFaceShowView").new("king_biography_candle")
      local name  = "sk_march_dragon2_face"
      local resPath = cc.FileUtils:getInstance():getWritablePath().."dresource/"
      local skin_file = resPath .. name.. ".atlas" 
      local skin_json = resPath .. "skinparticle/"..name..".json"
      local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
      
      if animationObj then
        animationObj:setAnimation(0,"walk_1" , true)
        animationObj:setScale(1.2)
      end

    self.ui.m_pNodeSpine:addChild(animationObj)
end

function SevenDayDragonSpineView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function SevenDayDragonSpineView:onCloseButtonClick()
    self:playClickSound()
    self:onClickBack()
end

function SevenDayDragonSpineView:onClickBack(  )
    self:call("closeSelf")
end

function SevenDayDragonSpineView:onTouchBegan( x,y )
    self.m_touchStartPt = cc.p(x, y)
    return true
end

function SevenDayDragonSpineView:onTouchMoved(x, y)
   
end

function SevenDayDragonSpineView:onTouchEnded( x,y )
     
	if cc.pGetDistance(self.m_touchStartPt, cc.p(x, y)) > 10 then
        return
    end

    if not isTouchInside(self.ui.m_touchLayer, x, y) then
        self:onClickBack()
    end
end

function SevenDayDragonSpineView:onEnter()
  
end

function SevenDayDragonSpineView:onExit()
end 

return SevenDayDragonSpineView