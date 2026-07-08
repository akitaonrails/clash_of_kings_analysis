---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE日志视图类-预留
---------------------------------------------------------------------------------------------
local colorEnemy = cc.c3b(255, 35, 35)
local colorPlayer = cc.c3b(35, 195, 225)

local PveBattleReportRoleNode = class("PveBattleReportRoleNode", cc.Layer)
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBattleReportRoleNode:ctor(params, isEnemy)
    utils.getExtendClass( "Template_ui" ):create(self,"PveBattleReportRoleNode.ccbi",0,viewSize,true,{
    })
	self:initView(params, isEnemy)
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveBattleReportRoleNode:initView(params,isEnemy)
    self.m_data = params
    local leftNum = atoi(params.soldier)
    local hurtNum = atoi(params.hurtSoldier)
    local allNum = atoi(params.maxSoldier)
    self.m_reporQuery = PveReportMgr.getInstance():getBattleReportQuery()

    local proTxt = string.join('',leftNum, '/', params.maxSoldier)
    self.ui.m_lbBlood:setString(proTxt)
    if isEnemy then
        self.ui.m_name:setColor(colorEnemy)
    else
        self.ui.m_name:setColor(colorPlayer)
    end
    local leftScale = params.soldier / params.maxSoldier
    local  hurtScale = (leftNum + hurtNum) / params.maxSoldier
    self.ui.m_clipRed:setScaleX(0)
    self.ui.m_clipGreen:setScaleX(leftScale)

    self.ui.m_sprFlag:setVisible(leftNum == 0)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local puid = playerInfo:getProperty("puid")
    self.ui.m_markPlayer:setVisible(puid == params.uid)

    if params.u_info then
        self.ui.m_name:setString(params.name)
        self:setPlayerHeadIcon(params.u_info)
    else
        self.ui.m_name:setString(self.m_reporQuery:getMonsterName(params.name))
        local monsterPic = self.m_reporQuery:getMonsterIcon(params.uid)
        local spr = utils.getSafeSprite(monsterPic, monsterPic)
        spr:setScale(0.4)
        self.ui.m_headNode:addChild(spr)
    end
end
---------------------------------------------------------------------------------------------
-- setPlayerHeadIcon -- 设置玩家头像
---------------------------------------------------------------------------------------------
function PveBattleReportRoleNode:setPlayerHeadIcon(u_info)
    local pic = u_info and u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    self.ui.m_headNode:removeAllChildren()
    local head = CCLoadSprite:call("createSprite", pic)
    head:setScale(0.45)
    self.ui.m_headNode:addChild(head)
    local picVer = tonumber(u_info and u_info.picVer or 0)
    local uid = self.m_data.uid
    local picfraId = u_info and u_info.picfraId
    picfraId = picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, pic, "", picVer, 60)
    self.ui.m_kuangNode:removeAllChildren()
    self.ui.m_kuangNode:addChild(headIcon)
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveBattleReportRoleNode:onCleanup()
    -- gNotifierCenter:ignoreScope(self)
end
return PveBattleReportRoleNode