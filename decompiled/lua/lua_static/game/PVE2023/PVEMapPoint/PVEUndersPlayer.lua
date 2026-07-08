--pve头像落地点
local PVEUndersPlayer = class("PVEUndersPlayer", cc.Node)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
 function PVEUndersPlayer:create(cityInfo)
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    local node = PVEUndersPlayer.new()
    utils.getExtendClass( "Template_ui" ):create(node,"PVEUndersPlayer.ccbi",0,nil,true,{})
    if node:initNode(cityInfo) then return node end
end

function PVEUndersPlayer:initNode(cityInfo)
    self:addBornAni()
    self.ctrl =  require("game.PVE2023.PVEMapCtl").getInstance()
    local pveConfig =self.ctrl:getPVEConfig()
    self.userStatusConfig = pveConfig:getSettingConfig("user_status")
    self.dyingTime = tonumber(self.userStatusConfig.k1  or 3600)
    local luaMap = cityInfo:call("getLuaMap")
    self.index =  cityInfo:getProperty("cityIndex")
     --头像基本
    local uid =  luaMap.ownerId
   
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
    local isSelf =  myUid ==  uid
   
    local picName =  isSelf and playerInfo:getProperty("pic") or luaMap.pic or ""
    local picVer =  isSelf and playerInfo:getProperty("picVer") or luaMap.picVer or 0
    local headUid = isSelf and myUid or uid
    self:setHeadIcon({uid = headUid,picVer = picVer,pic = picName},isSelf)
    --是否在线，不在线置灰
    local isOnline = true
    --self:setGray(not isOnline)
    --濒死显示
    local curToops = tonumber( luaMap.curToops or -1)
    
    if not luaMap.lastToopsTime then
        luaMap.lastToopsTime = 0
    end
    if curToops == 0 then
        local dyingEnd = tonumber(luaMap.lastToopsTime) + self.dyingTime
        self:setDying(curToops,dyingEnd)
    end
    if isSelf then
        local cityIndex = cityInfo:getProperty("cityIndex")
        local instance =  PVEMapController:call("getInstance")
        instance:call("setSelfPointIndex",cityIndex) 
    end
    self.isSelf =isSelf
    self:setScale(0.8)
    return true
end
function PVEUndersPlayer:addBornAni()
    local keyStr = "PVE_BORN"
    local key = keyStr..PlayerInfoController:getUid()
    local  value = cc.UserDefault:getInstance():getBoolForKey(key, false)  
    if value == false then
        cc.UserDefault:getInstance():setBoolForKey(key, true) 
        if  self.bornAni then
            self.bornAni:removeFromParent()
        end
        local ani = utils.createSpine( 'pvePlayerBorn' )
        if ani then
            ani:setAnimation(0, "animation", false)
            self.ui.m_aniNode:addChild(ani)
            self.bornAni = ani
        end
    end
end
function PVEUndersPlayer:setLvUpAni(aniTbl)
    if not self.isSelf then
       return
    end
    for k, v in ipairs(aniTbl or {}) do
        if v.key == "level" then
            if self.levelUpAni then
                self.levelUpAni:setAnimation(0, "animation", false)
                return
             end
             local ani = utils.createSpine( 'pveLvUp' )
             if ani then
                 ani:setAnimation(0, "animation", false)
                 self:addChild(ani)
                 self.levelUpAni = ani
             end
        end
    end
end
function PVEUndersPlayer:addReviseAni()
    local ani = utils.createSpine( 'pvePlayerBorn' )
    if ani then
        ani:setAnimation(0, "animation", true)
        self.ui.m_aniNode:addChild(ani)
        local function eventCb(event)
            ani:removeFromParent()
        end
        ani:registerSpineEventHandler(eventCb, spEventType.SP_ANIMATION_COMPLETE)
    end
    
end
function PVEUndersPlayer:setHeadIcon(user,isSelf)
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

function PVEUndersPlayer:setDying(hp,dyingEnd)
  
    self.ui.m_sprDead:setVisible(hp == 0 and dyingEnd >= getTimeStamp())
    self.ui.m_nodeDying:setVisible(hp == 0)
    self.ui.m_lbTime:setString("")
    self.ui.m_timeBg:setVisible(false)
    if hp == 0 then
        self:doDyingAction()
        if getTimeStamp() < dyingEnd then
            local leftTime = dyingEnd - getTimeStamp()
            self.ui.m_timeBg:setVisible(leftTime > 0)
            --濒死倒计时结束，死亡
            utils.attachCDForLabel( self.ui.m_lbTime, leftTime,{{func=function (  )
                self.ui.m_sprDead:setVisible(true)
                self.ui.m_timeBg:setVisible(false)
                self.ui.m_lbTime:setString("")
            end}})
        else
            self.ui.m_sprDead:setVisible(true)
        end
        
    else
        self:resetDyingAction()
    end
end
function PVEUndersPlayer:resetDyingAction()
    for i=1,2 do
        local spr =  self.ui["m_sprDying"..i]
        spr:setOpacity(255)
        spr:stopAllActions()
    end
end
function PVEUndersPlayer:doDyingAction()
    local FADE_TIME = 0.2
    local function itemAction(spr)
        local fadeIn   = cc.FadeIn:create(FADE_TIME)
        local fadeOut  = cc.FadeOut:create(FADE_TIME)
        local sequence = cc.Sequence:create(fadeIn, fadeOut)
        local action = cc.RepeatForever:create(sequence)
        spr:stopAllActions()
        spr:setOpacity(0)
        spr:runAction(action)
    end
    itemAction(self.ui.m_sprDying1)
    itemAction(self.ui.m_sprDying2)
end
function PVEUndersPlayer:setGray(is)
    CCCommonUtilsForLua:call("setSpriteGray", self.headPic, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_headKuang, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDi, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprZhuizi, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDying1, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDying2, is)
    CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprDead, is)
    if is then
       self:resetDyingAction()
    end
end
function PVEUndersPlayer:playReviseAni(tbl)
  
    if tbl.pointId and self.index ~=  tonumber(tbl.pointId) then
        return
    end
    if tbl.pve_special_effect_type and  tbl.pve_special_effect_type == PVEMapConst.POINT_EFFECT_CHANGE.PLAYER_REVISE then
       self:addReviseAni()
    end
   
end

function PVEUndersPlayer:onEnter()
    gNotifierCenter:listen("PVEUserData_Update", self.setLvUpAni, self)
    gNotifierCenter:listen("MSG_PVE_POINT_SPECIAL", self.playReviseAni, self)
end
function PVEUndersPlayer:onExit()
    gNotifierCenter:ignore("PVEUserData_Update", self.setLvUpAni, self)
    gNotifierCenter:ignore("MSG_PVE_POINT_SPECIAL", self.playReviseAni, self)
end
function addPVEUndersPlayer( index )
    local instance =  PVEMapController:call("getInstance")
    local cityInfo = instance:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
 
    local parent = instance:call("getMapLayerPlayerPoint")
    
    local pos = instance:call("getViewPtByIndex",index)   
    local point = instance:call("getTilePtByIndex",index)     
    local ret = CCArray:create()
    Dprint("addPVEUndersPlayer-----",point.x,point.y)
    local under = PVEUndersPlayer:create(cityInfo)
    --under:setTag(index)
    parent:addChild(under)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    return ret
end



return PVEUndersPlayer
