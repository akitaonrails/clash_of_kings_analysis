--pve行军形象
local PVEMarchNode = class("PVEMarchNode", cc.Node)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
function PVEMarchNode:create(marchHead)
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    local node = PVEMarchNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"PVEUndersPlayer.ccbi",0,nil,true,{})
    if node:initNode(marchHead) then return node end
end

function PVEMarchNode:initNode(marchHead)
 
   
    --头像基本
    local uid =  marchHead.ownerUid or marchHead.uid
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
    local isSelf =  myUid ==  uid
    local picName =  isSelf and playerInfo:getProperty("pic") or ( marchHead.pic) or ""
    local picVer =  isSelf and playerInfo:getProperty("picVer") or marchHead.picVer or 0
    local headUid = isSelf and myUid or uid
    self:setHeadIcon({uid = headUid,picVer = picVer,pic = picName},isSelf)
    --是否在线，不在线置灰
    local isOnline = true
    --self:setGray(not isOnline)
    self:setScale(0.8)
    return true
end
function PVEMarchNode:addFlyAni(posY)
    if  self.ani then
        self.ani:setAnimation(0, "animation", true)
        self.ani:setPositionY(posY or 0)
        return 
    end
    local ani = utils.createSpine( 'pvePlayerPiao' )
    if ani then
        self.ui.m_aniNode:addChild(ani)
        ani:setAnimation(0, "animation", true)
        ani:setPositionY(posY or 0)
        self.ani = ani
    end
end
function PVEMarchNode:setHeadIcon(user,isSelf)
    self.ui.m_nodeHead:removeAllChildren()
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", user.uid, user.pic, "", user.picVer, 80)
    self.ui.m_nodeHead:addChild(headIcon)
    local HEAD_PIC = isSelf and PVEMapConst.HEAD_PIC.PLAYER or PVEMapConst.HEAD_PIC.OTHER
    local kuangSF = CCLoadSprite:call("getSF", HEAD_PIC.kuang..".png")
    if kuangSF then
        self.ui.m_headKuang:setSpriteFrame(kuangSF)
    end

    local diSF = CCLoadSprite:call("getSF", HEAD_PIC.di..".png")
    if diSF then
        self.ui.m_sprDi:setSpriteFrame(diSF)
    end

    local zhuiziSF = CCLoadSprite:call("getSF", HEAD_PIC.zhuizi..".png")
    if zhuiziSF then
        self.ui.m_sprZhuizi:setSpriteFrame(zhuiziSF)
    end
end

function PVEMarchNode:setGray(is)
    CCCommonUtilsForLua:call("setSpriteGray", self.headPic, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_headKuang, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDi, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprZhuizi, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDying1, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDying2, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDead, is)
end

function PVEMarchNode:onEnter()
    gNotifierCenter:listen("PVEUserData_Update", self.setLvUpAni, self)
end

function PVEMarchNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

function PVEMarchNode:setLvUpAni(aniTbl)
    if not self.isSelf then
       return
    end

    for k, v in ipairs(aniTbl or {}) do
        if v.key == "action" then
            self.ui.m_nodeActionAni:setPositionY(85)
            self.ui.m_nodeActionAni:setVisible(true)
            self.ui.m_lbAction:setString(v.add)
            self.ui.m_nodeActionAni:stopAllActions()
            local mv = cc.MoveTo:create(1, ccp(0, 100))
            local callfunc = cc.CallFunc:create(
                                function()
                                    self.ui.m_nodeActionAni:setVisible(false)
                                end )
            local sequence = cc.Sequence:create(mv, callfunc)
            self.ui.m_nodeActionAni:runAction(sequence)
        end
    end
end

return PVEMarchNode