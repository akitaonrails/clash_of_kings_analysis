--battlePass皮肤奖励预览图
local BattlePassAvatarPreView = class("BattlePassAvatarPreView", function()
    return PopupBaseView:create() 
end)
function BattlePassAvatarPreView:create(avatar_name)
    avatar_name = avatar_name or "battlePass_avatar"
    local node = BattlePassAvatarPreView.new()
    Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView_ui"):create(node, 0)
    if node:initNode(avatar_name) then 
        return node 
    end
end

function BattlePassAvatarPreView:initNode( avatar_name )
    self:initBase(avatar_name)
	return true
end

function BattlePassAvatarPreView:initBase(avatar_name)    
	--城堡信息k1
	self.castleName = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k1"), "|")
    --城堡位置k2
    self.castPosition = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k2"), "|")
    --城堡缩放k3
    self.scaleNum = splitString(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k3"), "|") 
    --背景图片k4
    self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k4") or ""
    --标题k5
    self.titleDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k5") or ""
    --描述k6
    self.descDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", avatar_name, "k6") or ""
    if self.descDialog ~= "" then
        self.ui.m_avatarDesc:setString(getLang(self.descDialog))
    end
    if self.titleDialog ~= "" then
        self.ui.m_subTitle:setString(getLang(self.titleDialog))
    end
	self:changeBg()
	self:addCastleAvatar()
end

--替换配置背景图
function BattlePassAvatarPreView:changeBg()
	if self.bgPic and self.bgPic ~= "" then		
        local sf = CCLoadSprite:call("getSF",self.bgPic..".png")
        if sf then
            self.ui.m_sprBG:setSpriteFrame(sf)
            self.ui.m_sprBG:setScale(1.3)            
        end
    else
        CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
        local adName = "57153_ad_5.png"
        local adSprSF = CCLoadSprite:call("getSF", adName)            
        if adSprSF then
            self.ui.m_sprBG:setSpriteFrame(adSprSF)
        end
	end
end

--添加要显示的城堡
function BattlePassAvatarPreView:addCastleAvatar()
	local function addAvatar(castleName, castPosition, scaleNum, node)
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(castleName)
        node:addChild(avatarShow)
        if castPosition ~= "" then
            local pos = string.split(castPosition,";")
            avatarShow:setPosition(ccp(pos[1],pos[2]))
        end

        avatarShow:setScale(scaleNum)
	end
    if self.castleName and #self.castleName > 0 then
        local showNode = cc.Node:create()
        self.ui.m_castleNode:removeAllChildren()
        self.ui.m_castleNode:addChild(showNode)

        for index, castleName in ipairs(self.castleName) do
            local castPosition = self.castPosition[index] or ""
            local scaleNum = self.scaleNum[index] or 1

            addAvatar(castleName, castPosition, scaleNum, showNode)
        end			
    end

end

function BattlePassAvatarPreView:onEnter( )
end

function BattlePassAvatarPreView:onExit( )
end

function BattlePassAvatarPreView:onClickBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call("closeSelf")
end

return BattlePassAvatarPreView