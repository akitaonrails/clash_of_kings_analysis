
local HeroMarchSkinView = class("HeroMarchSkinView", PopupBaseView)

function HeroMarchSkinView:create(itemId, skinName)
    local view = HeroMarchSkinView.new()
    view:initView(itemId, skinName)
    return view
end

function HeroMarchSkinView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"HeroMarchSkinView.ccbi",0,nil,true,{"", ""})
end

function HeroMarchSkinView:initView(itemId,skinName)
    local _ainfo = AvatarController:call("getAvatarInfoByGoodsId", itemId)
    if _ainfo then
        local _resName =  _ainfo:call("getName")
        local avatarType = _ainfo:call("getAvatarType")
        if avatarType ~= AvatarType_HeroSkin then
            return
        end
        if _ainfo:call("isResOk") == false then
            -- E100091=领主大人，资源下载中，请稍后尝试操作。
            -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"), 3, 0, true)
        end
    else
        return 
    end
    
    registerTouchHandler(self)
    self.ui.m_titleTxt:setString(getLang(skinName))

    local clipSize = self.ui.m_showNode:getContentSize()
    self.m_clipNode = CCClipNode:call("create", clipSize.width, clipSize.height)
    self.ui.m_showNode:addChild(self.m_clipNode)

    local arcBg = CCLoadSprite:createSprite("arcdlg.png")
    arcBg:setPosition(clipSize.width / 2, clipSize.height / 2)
    arcBg:setScale(9.0, 6.0)
    self.m_clipNode:addChild(arcBg)

    local arr = CCArray:create()
    arr:addObject(CCInteger:create(atoi(itemId)))
    self.virtualWorld = VirtualWorld:call("createForLua", arr)
    self.virtualWorld:setPosition(0, -430)
    self.m_clipNode:addChild(self.virtualWorld)

    return true
end

function HeroMarchSkinView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end
    return false
end

function HeroMarchSkinView:onTouchMoved(x, y)

end

function HeroMarchSkinView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        self:call("closeSelf")
    end
end

return HeroMarchSkinView

