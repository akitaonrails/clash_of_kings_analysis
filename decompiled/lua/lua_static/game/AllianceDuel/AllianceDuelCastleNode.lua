-- 联盟对决城堡和要塞点
local AllianceDuelCastleNode = class("AllianceDuelCastleNode",
    function()
        return cc.Layer:create()
    end
)

local ccBlue = cc.c3b(0,191,255)
local ccRed = cc.c3b(220,20,60)

AllianceDuelCastleNode.__index = AllianceDuelCastleNode

function AllianceDuelCastleNode:create(params)
    local ret = AllianceDuelCastleNode.new()
    require("game.AllianceDuel.AllianceDuelCastleNode_ui"):create(ret)
    if ret then
        ret:initView(params)
    end
    return ret
end

function AllianceDuelCastleNode:initView(params)
    self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
    if params == nil then
        return
    end
    self.m_params = params
    self.m_isEnemy = 0
    -- dump(self.m_params, "AllianceDuelCastleNode:initView", 10)
    self.can_op_castle = "1"
    self.can_exchange = false
    self.m_pointIndex = (self.m_params.point.x - 1) * 8 + self.m_params.point.y - 1
    if self.m_params.period == self.adCtrl.m_battlePeriod.preMarch 
        or self.m_params.period == self.adCtrl.m_battlePeriod.prepare then
        self.ui.m_btnCastle:setVisible(true)
    else
        self.ui.m_btnCastle:setVisible(false)
    end
    self:setCastlePic()
end

function AllianceDuelCastleNode:changeOccupyFlag(type)
    if type == 1 then -- 自己城堡
        self.ui.m_sprCastle1:setVisible(true)
        self.ui.m_sprCastle2:setVisible(false)
        self.ui.m_lblInfo:setColor(ccBlue)
        self:setBattleResultParticleAni(true, "blue")
    else -- 他人城堡
        self.ui.m_sprCastle1:setVisible(false)
        self.ui.m_sprCastle2:setVisible(true)
        self.ui.m_lblInfo:setColor(ccRed)
        self:setBattleResultParticleAni(true, "red")
    end
end

function AllianceDuelCastleNode:setCastlePic()
    local point = self.m_params.point
    local castleType = self.m_params.castleType
    if castleType == 0 then -- 要塞类型 
        if point.y > 8 then -- 敌方要塞
            self.ui.m_sprCastle1:setVisible(false)
            self.ui.m_sprCastle2:setVisible(true)
            self.ui.m_lblInfo:setColor(ccRed)
        else
            self.ui.m_sprCastle1:setVisible(true)
            -- 布局期和模拟期空要塞显示
            self:setEmptyCastleShow(true)

            self.ui.m_sprCastle2:setVisible(false)
            self.ui.m_lblInfo:setColor(ccBlue)
        end
        self.ui.m_layerCastle:setVisible(true)
    else -- 城堡类型
        local cityPic = "" 
        local allianInfo = ""
        local sid = 0
        if point.x == 1 and point.y == 1 then -- 己方城堡
            cityPic = "alliance_duel_city_1.png"
            self.ui.m_allianceName:setColor(ccBlue)
            allianInfo = self.m_params.info.m_aInfo
            sid = math.max(0, tonumber(self.m_params.info.m_sid) or 0)
        else
            cityPic = "alliance_duel_city_2.png"
            self.ui.m_allianceName:setColor(ccRed)
            allianInfo = self.m_params.info.o_aInfo
            sid = math.max(0, tonumber(self.m_params.info.o_sid) or 0)
        end
        self.ui.m_sprCity:setSpriteFrame(CCLoadSprite:call("loadResource", cityPic))
        self.ui.m_allianceInfo:setVisible(true)

        --  联盟旗帜
        local icon,name = self:getAllianceInfo(allianInfo, sid)
		local flag = AllianceFlagPar:call("create", icon .. ".png")
        flag = tolua.cast(flag, "cc.Node")
        flag:setScale(80/flag:getContentSize().width)
        self.ui.m_nodeAllianceFlag:addChild(flag)
        self.ui.m_allianceName:setString(name)
    end
end

-- 联盟旗帜
function AllianceDuelCastleNode:getAllianceInfo(infoStr, sid)
    local icon = "Allance_flay"
    local name = "COK_ROBBOT"
	if infoStr and infoStr ~= "" then
		local tbl = utils.jsonDecode(infoStr)
        icon = tbl.icon
        name = tbl.name
	end
	if icon == "" then
		icon = "Allance_flay"
    end
    name = string.format("%s(#%s)", name, sid)
	return icon,name
end

-- 布局期和模拟期空要塞显示
function AllianceDuelCastleNode:setEmptyCastleShow(isShow)
    if self.m_params.period == self.adCtrl.m_battlePeriod.prepare 
        or self.m_params.period == self.adCtrl.m_battlePeriod.simulate then
        self.ui.m_sprCastle3:setVisible(isShow)
        self.ui.m_sprCastle1:setVisible(not isShow)
    end

    self:setDefendTips(isShow)
end

-- 布局期显示提示 “点击驻守”
function AllianceDuelCastleNode:setDefendTips(isShow)
    if (self.m_params.period == self.adCtrl.m_battlePeriod.prepare 
        or self.m_params.period == self.adCtrl.m_battlePeriod.preMarch)
        and isShow and self.m_params.point.y < 9 then
        self.ui.m_layerDefend:setVisible(isShow)
    else
        self.ui.m_layerDefend:setVisible(false)
    end
end

-- 要塞信息
function AllianceDuelCastleNode:setOccupyInfo(occupyInfo)
    if occupyInfo.oname then  -- 操作导致占领关系的变化
        if occupyInfo.uid == utils.getSelfUid() then
            occupyInfo.pic = GlobalData:call("getPlayerInfo"):getProperty("pic")
            occupyInfo.picVer = GlobalData:call("getPlayerInfo"):getProperty("picVer")
            occupyInfo.picfraId = GlobalData:call("getPlayerInfo"):getProperty("pic")
        end
        self:updateInfo(occupyInfo.oname, occupyInfo, 0)
    else
        -- 初始化进来和推送过来的占领信息
        if occupyInfo.name and occupyInfo.name ~= "" then
            local tbl = utils.jsonDecode(occupyInfo.name)
            self:updateInfo(tbl.name, tbl, occupyInfo.push)
        else
            self.ui.m_layerInfo:setVisible(false)
            self.ui.m_playerHead:setVisible(false)
            -- 布局期和模拟期空要塞显示
            self:setEmptyCastleShow(true)
        end

        -- 敌方城堡信息
        self.m_isEnemy = occupyInfo.isEnemy or 0
    end
end

-- 更新要塞信息
function AllianceDuelCastleNode:updateInfo(name, info, push) -- push:是否是push
    if name and name ~= "" then
        self.ui.m_layerInfo:setVisible(true)
        -- 布局期和模拟期空要塞显示
        self:setEmptyCastleShow(false)
        self.ui.m_lblInfo:setString(name)
        self.ui.m_playerHead:setVisible(true)
        self:setPlayerHead(info)
        if info.uid == utils.getSelfUid() then 
            if push == 0 then
                self.adCtrl:setOccupyIndex(self.m_pointIndex)
            elseif push == 1 and self.can_op_castle == "0" then
                self.ui.m_lblInfo:setString("")
                self.ui.m_layerInfo:setVisible(false)
                self.ui.m_playerHead:setVisible(false)
            end
        end
    else
        self.ui.m_layerInfo:setVisible(false)
        self.ui.m_playerHead:setVisible(false)
         -- 布局期和模拟期空要塞显示
         self:setEmptyCastleShow(true)
    end
end

-- 玩家头像
function AllianceDuelCastleNode:setPlayerHead(info) 
    self.ui.m_headNode:removeAllChildren()
	local head = info.pic or "g044"
	head = head .. ".png"
	local uid = info.uid
	local picVer = info.picVer
	local picfraId = info.picfraId
	local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 60)
	self.ui.m_headNode:addChild(picSpr)
end


function AllianceDuelCastleNode:onEnter()
    local function callback1(params)
        local tbl = dictToLuaTable(params)
        self.can_op_castle = tbl.can_op_castle
	end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgOpCastle")
    registerScriptObserver(self, self.updateExchangeTroopsStatus, "msgAllianceDuelExchangeTroops")
end

function AllianceDuelCastleNode:onExit()
    if self.m_entryId then
		self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		self.m_entryId = nil
    end
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgOpCastle")
    unregisterScriptObserver(self, "msgAllianceDuelExchangeTroops")
end

function AllianceDuelCastleNode:updateExchangeTroopsStatus(params)
    local tbl = dictToLuaTable(params)
    self.can_exchange = (tbl.isBegin == "1")
    self.fromIndex = tonumber(tbl.fromIndex)
    if self.fromIndex == self.m_pointIndex then
        -- 换防时显示城堡特效
        self:setBattleResultParticleAni(self.can_exchange, "blue")
    end
end

function AllianceDuelCastleNode:onClickBtnCastle()
    -- 盟主换防时点击
    if self.fromIndex and self.can_exchange == true and 
    (self.m_params.point.y < 9 and self.can_op_castle == "1") then
        if self.fromIndex == self.m_pointIndex then
            LuaController:flyHint("", "", getLang("624064"))   --请选择其他城池换防
        else
            self.adCtrl:requestData(self.adCtrl:getMsgStr("adjust"), {fromIndex=self.fromIndex, toIndex=self.m_pointIndex})
        end
        return
    end

    -- 布局期可配置自己的半场，布局后有段动画期不可操作
    if (self.m_params.point.y < 9 and self.can_op_castle == "1") -- 己方城堡可操作时
      or (self.m_params.point.y >= 9 and self.m_isEnemy == 1) then 

        -- 侦查地方的index变化
        if self.m_params.point.y >= 9 and self.m_isEnemy == 1 then
            self.m_pointIndex = (self.m_params.point.x - 1) * 8 + 16 - self.m_params.point.y
        end
        local view = Drequire("game.AllianceDuel.AllianceDuelSoldierInfoView"):create({pointIndex = self.m_pointIndex, isEnemy = self.m_isEnemy})
        PopupViewController:addPopupView(view)
    else

    end
end

-- 要塞上方显示战斗动画
function AllianceDuelCastleNode:delayShowAni()
    self:setCityParticleAni(true)
end

-- 要塞上方显示战斗结果文本
function AllianceDuelCastleNode:showResultLabel(data)
    -- 此路占空城1,此路获胜2,此路失败3
    self.ui.m_lblResult:setVisible(true)
    if data.t == 1 or data.t == 2 then
        self.ui.m_lblResult:setString(getLang("623953"))
    else
        self.ui.m_lblResult:setString(getLang("623954"))
    end 
    self:runAction(utils.getDelayAction(2,function (  )
        self.ui.m_lblResult:setVisible(false)
    end))
end

function AllianceDuelCastleNode:setCityParticleAni(isAdd)
    self.ui.m_layerCityAni:removeAllChildren()
    if isAdd == true then
        self.ui.m_layerCityAni:setVisible(true)
        local json = "lianmengzhanzheng.json"
        local atlas = "sk_lianmengzhanzheng.atlas"
        local animationName = "animation"
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local jsonFile = rootPath .. json
        local atlasFile = rootPath .. atlas
        if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, animationName, true)
                animationObj:setPosition(80, 60)
                self.ui.m_layerCityAni:addChild(animationObj)
            end
        end

        local lianmengzhanzheng_par = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/lianmengzhanzheng_par.plist")
        lianmengzhanzheng_par:setPosition(80, 60)
        lianmengzhanzheng_par:setScale(1)
        self.ui.m_layerCityAni:addChild(lianmengzhanzheng_par)
    end
end

function AllianceDuelCastleNode:setBattleResultParticleAni(isAdd, aniName)
    self.ui.m_layerBattleResultAni:removeAllChildren()
    if isAdd == true then
        self.ui.m_layerBattleResultAni:setVisible(true)
        local json = "occupyfort.json"
        local atlas = "sk_occupyfort.atlas"
        local animationName = aniName  -- "blue" 和 "red"
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local jsonFile = rootPath .. json
        local atlasFile = rootPath .. atlas
        if cc.FileUtils:getInstance():isFileExist(jsonFile) and cc.FileUtils:getInstance():isFileExist(atlasFile) then
            local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
            if animationObj then
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, animationName, false)
                animationObj:setPosition(80, 0)
                self.ui.m_layerBattleResultAni:addChild(animationObj)
            end
        end

        local zhanlingyaosai = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/zhanlingyaosai.plist")
        zhanlingyaosai:setPosition(80, 60)
        zhanlingyaosai:setScale(1)
        self.ui.m_layerBattleResultAni:addChild(zhanlingyaosai)
    end
end

return AllianceDuelCastleNode
