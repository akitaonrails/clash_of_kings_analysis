local NationalWarCountryTile =
    class(
    "NationalWarCountryTile",
    function()
        return cc.Layer:create()
    end
)

NationalWarCountryTile.__index = NationalWarCountryTile
function NationalWarCountryTile:create(params)
    local ret = NationalWarCountryTile.new()
    require("game.NationalWar.NationalWarCountryTile_ui"):create(ret)
    if ret then
        ret:initView(params)
    end
    return ret
end

function NationalWarCountryTile:initView(params)
    if params == nil then
        return
    end
    -- dump(params, "NationalWarCountryTileCCCCCC", 10)
    self.params = params
    self.nwCtl= require("game.NationalWar.NationalWarController").getInstance()

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    
    self:unschedule()
    self:setKingInfo()
    self:setServerInfo()
    self:setFlagInfo()
    self:setKingCastlePic()
    self:setWarStatus()
end

function NationalWarCountryTile:setServerInfo()
    if self.params.type == 0 then
        -- 服务器名
        if self.params.data.name ~= nil then
            self.ui.m_lblServerName:setString(self.params.data.name .. "#" .. self.params.data.serverId)
        else
            self.ui.m_lblServerName:setString("")
        end

        -- 显示自己国家的标志
        if PlayerInfoController:getCrossFightSrcServerId() == -1 and PlayerInfoController:getSelfServerId() == tonumber(self.params.data.serverId) then
            self.ui.m_sprOwn:setVisible(true)
            self:setCityParticleAni()
        else
            self.ui.m_sprOwn:setVisible(false)
            self.ui.m_layerCityAni:setVisible(false)
            self.ui.m_layerCityAni:removeAllChildren()
            self.ui.m_sprCountry:removeAllChildren()
        end
    else
        -- 归属的国家
        if self.params.data.ownerServerId ~= nil and self.params.data.ownerServerId ~= "" and tonumber(self.params.data.ownerServerId) > 0 then
            self.ui.m_lblServerName:setString(_lang_1("9200771", ("" .. self.params.data.ownerServerId)))
        else
            self.ui.m_lblServerName:setString(_lang_1("9200771", _lang("108714")))
        end
    end
end

function NationalWarCountryTile:setKingInfo()
    if self.params.type == 0 then
        -- 国王名称
        self.ui.m_layerKingInfo:setVisible(true)
        if self.params.data.kingName ~= nil then
            local kingNameStr = self.params.data.kingName
            if kingNameStr == "" then
                kingNameStr = _lang("108714")
            end
            self.ui.m_lblKingName:setString(_lang_1("110025", kingNameStr))
        else
            self.ui.m_lblKingName:setString(_lang_1("110025", _lang("108714")))
        end
        self.ui.m_sprKingIcon:setPositionX(
            -self.ui.m_lblKingName:getContentSize().width / 2 + self.ui.m_lblKingName:getPositionX() - 20
        )

        -- 添加远征星级
        if CCCommonUtilsForLua:call("isFunOpenByKey", "country_star") then
            local param = {num = tonumber(self.params.data.countryStar) or 0,scale = 0.45,parent = self.ui.m_nodeStar}
            Drequire("game.fortress.ExpeditionStarNode"):create(param)
        end
        
    else
        self.ui.m_layerKingInfo:setVisible(false)
    end
end

function NationalWarCountryTile:setFlagInfo()
    -- 国旗
    if self.params.data.banner ~= nil then
        local banner = self.params.data.banner
        --大陆地区，看到台湾的，都成了大陆的国旗
        if banner == "TW" and CCCommonUtilsForLua:call("checkTaiWanFlag") then
            banner = "CN"
        elseif banner == "HK" then
            banner = CCCommonUtilsForLua:call("changeHKToChinaFlag", banner)
        end
        banner = CCCommonUtilsForLua:call("changeChinaFlag", banner)
        banner = banner .. ".png"
        local sf = CCLoadSprite:call("getSF", banner)
        if sf then
            local spr = CCFlagWaveSprite:call("create", sf)
            if spr then
                local polo = CCLoadSprite:createSprite("flag_banner.png")
                polo:setPosition(ccp(-17, 15))
                self.ui.m_bannerNode:addChild(polo)
                tolua.cast(spr, "cc.Sprite")
                spr:setScale(0.35)
                spr:setPositionY(30)
                self.ui.m_bannerNode:addChild(spr)
            end
        end
    end
end

function NationalWarCountryTile:setKingCastlePic()
    local pic = "server_1.png"
    if self.params.type == 0 then
        -- 王国图片
        if self.params.data.serverId ~= nil then
            local cityIconIndex = self.nwCtl:getServerCityIcon(tonumber(self.params.data.serverId))
            pic = string.format("server_%d.png", cityIconIndex)
        end
        self.ui.m_sprCountry:setScale(1)
    elseif self.params.type == 1 then
        pic = "wz_lv1_.png"
        self.ui.m_sprCountry:setScale(0.35)
    elseif self.params.type == 2 then
        pic = "wz_lv2_.png"
        self.ui.m_sprCountry:setScale(0.5)
    else
        pic = "wz_lv3_.png"
        self.ui.m_sprCountry:setScale(0.7)
    end
    self.ui.m_sprCountry:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
end

function NationalWarCountryTile:setWarStatus()
    --【Awen】彩虹罩
    if CCCommonUtilsForLua:isFunOpenByKey("rainbow_cover") then
        self.ui.m_sprProtectStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "protect_caise.png"))
    else
        self.ui.m_sprProtectStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "ek_protect.png"))
    end
    self.ui.m_sprAttStatus:setSpriteFrame(CCLoadSprite:call("loadResource", "icon_Allance_team_attack01.png"))

    if self.params.type == 0 then
        self.ui.m_layerWarStatus:setVisible(false)
    else
        self.ui.m_layerWarStatus:setVisible(false)
        if self.params.data.state == "1" then -- 准备
            self.ui.m_sprAttStatus:setVisible(false)
            self.ui.m_sprProtectStatus:setVisible(false)
            self.ui.m_lblWarStatus:setString(_lang("165175"))
        elseif self.params.data.state == "2" then -- 和平
            self.ui.m_sprAttStatus:setVisible(false)
            self.ui.m_sprProtectStatus:setVisible(true)
            self.v_scheduleId =
                self:getScheduler():scheduleScriptFunc(
                function(dt)
                    self:update(dt)
                end,
                1,
                false
            )
        elseif self.params.data.state == "3" then -- 争夺
            self.ui.m_sprAttStatus:setVisible(true)
            self.ui.m_sprProtectStatus:setVisible(false)
            self.v_scheduleId =
                self:getScheduler():scheduleScriptFunc(
                function(dt)
                    self:update(dt)
                end,
                1,
                false
            )
        else
            self.ui.m_layerWarStatus:setVisible(false)
        end
    end
end

function NationalWarCountryTile:onEnterFrame()
end

function NationalWarCountryTile:onEnter()
end

function NationalWarCountryTile:onExit()
    self:unschedule()
end

function NationalWarCountryTile:unschedule()
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

function NationalWarCountryTile:update(dt)
    if self.params.endtime then
        local now = getTimeStamp() * 1000
        local delayTime = 0 -- 延迟3s发送命令
        if now > self.params.endtime + delayTime then
            self.params.endtime = now
        end

        local leftTime = self.params.endtime - now
        if leftTime <= 0 then
        -- self:sendCmdGetData()
        end
        if self.params.data.state == "2" then
            self.ui.m_lblWarStatus:setString(_lang_1("9200768", format_time((leftTime) / 1000)))
        else
            self.ui.m_lblWarStatus:setString(_lang_1("138322", format_time((leftTime) / 1000)))
        end
    end
end

function NationalWarCountryTile:onClickBtnCountry()
    local worldMapView = WorldMapView:call("instance")
    if worldMapView and self.params.data.serverId then
        PopupViewController:call("forceClearAll", true)
        WorldMapView:call("gotoTilePoint1", ccp(600, 600), tonumber(self.params.data.serverId), true)
    end
end

function NationalWarCountryTile:setCityParticleAni()
    self.ui.m_layerCityAni:setVisible(true)
    self.ui.m_layerCityAni:removeAllChildren()
    self.ui.m_sprCountry:removeAllChildren()
    
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local xkzc_1 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_1.plist")
    local xkzc_2 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_2.plist")
    local xkzc_0 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_0.plist")
    local xkzc_01 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_01.plist")
    local xkzc_02 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_02.plist")
    local xkzc_03 = ParticleController:call("createParticleForLua", rootPath .. "skinparticle/xkzc_03.plist")
    xkzc_1:setPosition(cc.p(40,130))
    xkzc_2:setPosition(cc.p(180,130))
    xkzc_0:setPosition(cc.p(110,80))
    xkzc_01:setPosition(cc.p(90,60))
    xkzc_02:setPosition(cc.p(105,50))
    xkzc_03:setPosition(cc.p(130,50))
    xkzc_1:setScale(1)
    xkzc_2:setScale(1)
    xkzc_0:setScale(1)
    xkzc_01:setScale(1)
    xkzc_02:setScale(1)
    xkzc_03:setScale(1)
    self.ui.m_layerCityAni:addChild(xkzc_1)
    self.ui.m_layerCityAni:addChild(xkzc_2)
    self.ui.m_layerCityAni:addChild(xkzc_0)
    self.ui.m_sprCountry:addChild(xkzc_01)
    self.ui.m_sprCountry:addChild(xkzc_02)
    self.ui.m_sprCountry:addChild(xkzc_03)
end

function NationalWarCountryTile:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprCountry, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function NationalWarCountryTile:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:onClickBtnCountry()
end

return NationalWarCountryTile
