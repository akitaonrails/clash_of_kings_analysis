-- @Author:fenghaibin 
-- @Date: 2022-06-06
-- @Description: 决战暗影岛 崇拜功能页面
local NA_AdoreView = class("NA_AdoreView", PopupBaseView)
function NA_AdoreView:ctor(fromTile)
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    utils.getExtendClass( "Template_ui" ):create(self,"NA_AdoreView.ccbi",0,nil,true,
    {'onCloseButtonClick','onClickAdore'})
    self.m_ctrIns = require("game.NightArena.NA_Controller").getInstance()
    self:initView(fromTile)
    self:registerTouchFuncs()
end

function NA_AdoreView:initView(fromTile)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_adoreBtn, getLang('52045652'))
    self.m_canAdore = self.m_ctrIns:checkCanAdore()
    self.ui.m_adoreBtn:setEnabled(self.m_canAdore)
    local topPlayerInfo = self.m_ctrIns:getTopPlayInfo()
    if not table.isNilOrEmpty(topPlayerInfo) then
        local node = CCCommonUtilsForLua:makeRolePortrait(topPlayerInfo.pic)
        if node then
            self.ui.m_playerNode:addChild(node)
        else
            local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", topPlayerInfo.pic)
            local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 500, true)
            self.ui.m_playerNode:addChild(icon)
        end

        if topPlayerInfo.npavatar then
            local statusId = topPlayerInfo.npavatar.sid
            local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
            if ainfo then 
                local skinName = ainfo:call("getName")
                local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
                if avatarShow then
                    self.ui.m_defaultNameBg:setVisible(false)
                    self.ui.m_nameNode:addChild(avatarShow)
                end
            end
        end
        
        self.ui.m_playerName:setString(topPlayerInfo.name)
        self.ui.m_desInfo:setString(getLang('52045653'))
        self.m_topPlayerInfo = topPlayerInfo
        if fromTile then
            self:runAction(utils.getDelayAction( 0.1, function (  )
                self:showAdoreConfirm()
            end ))
        end
    end
end

function NA_AdoreView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end

function NA_AdoreView:onTouchMoved(x, y)
end

function NA_AdoreView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end

function NA_AdoreView:onCloseButtonClick()
    self:closeSelf()
end

function NA_AdoreView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function NA_AdoreView:onClickAdore()
    if not self.m_topPlayerInfo then
        return
    end
    self:showAdoreConfirm()
end

function NA_AdoreView:showAdoreConfirm()
    if not self.m_canAdore then
        return
    end
	local fun = function(  )
        self.ui.m_adoreBtn:setEnabled(false)
		self.m_ctrIns:reqPlayerAdore()
	end
	--52045654=你将获得大幅度属性提升，并立即治疗完成50%士兵。\n请确认是否选择当“{0}”的崇拜者？\n选择后不能更改。
    YesNoDialog:call("show", getLang("52045654",self.m_topPlayerInfo.name), cc.CallFunc:create(fun))
end

return NA_AdoreView