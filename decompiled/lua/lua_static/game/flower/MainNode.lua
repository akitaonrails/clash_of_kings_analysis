local MainNode = class("MainNode", cc.Layer)

function MainNode:ctor(size)
    self.size = size
    Drequire("game.flower.FlowerMainNode_ui"):create(self, 0, size)
    self.ctrl = require("game.flower.FlowerController").getInstance()
    self:initNode()
end

function MainNode:initNode()
    CCLoadSprite:call("doResourceByCommonIndex", 307, true)
    -- 适配
    CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_nodeBottom, NODEPOS_X.BOTTOM)
    self:initParticle()
    self:initSpine()
    self:initAvatar()
    self:initUI()
    return true
end

function MainNode:initParticle()
    local tblParticle = 
    {
		"dot_blue",
		"dot_yellow",
    }
    
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    for _, v in ipairs(tblParticle) do
        local plistPath = string.join("", rootPath, "skinparticle/", v, ".plist")
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setPosition(self.size.width / 2, self.size.height / 2)
            self:addChild(particle)
        end
    end
end

function MainNode:refreshNode()
    for index = 1, 3 do
        self.ui["m_no" .. index .. "TextS"]:setString(getLang("42600042"))
    end

    if self.ctrl.top3Arr then
        local count = #self.ctrl.top3Arr
        for index = 1, count do
            local data = self.ctrl.top3Arr[index]
            local info = data.u_info
            local score = atoi(data.score)
            local abbr = info.abbr
            local name = info.name
            local sid = data.sid
            local finalStr = ""
            if abbr ~= "" then
                finalStr = string.join("", "(", abbr, ")", name)
            else
                finalStr = name
            end
            self.ui["m_no".. index .. "Text"]:setString(finalStr)
            self.ui["m_no" .. index .. "TextK"]:setString(getLang("E100208", sid))
            self.ui["m_no" .. index .. "TextS"]:setString(getLang("42600007", CC_CMDITOA(score)))

            local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info.uid, info.pic, info.picfraId, atoi(info.picVer), 58)
            self.ui["m_no" .. index .. "Node"]:removeAllChildren()
            self.ui["m_no" .. index .. "Node"]:addChild(headIcon)

            -- local body = info.pic .. "_middle.png"
            local body = CCCommonUtilsForLua:call("getGeneralMiddleIcon", info.pic)
            local icon = CCLoadSprite:createSprite(body, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_MIDDLE)
            CCCommonUtilsForLua:setSpriteMaxSize(icon, 218, true)
            self.ui["m_no" .. index .. "BodyNode"]:removeAllChildren()
            self.ui["m_no" .. index .. "BodyNode"]:addChild(icon)
        end
    end 

    self.ui.m_text1:setString(getLang("42600008", CC_CMDITOA(self.ctrl.beauty)))
    self.ui.m_text3:setString(getLang("42600009", CC_CMDITOA(self.ctrl.knight)))
    self.ui.m_text5:setString(getLang("42600065", CC_CMDITOA(self.ctrl.curKnight)))

    if self.ctrl.rank <= 0 then
        self.ui.m_text2:setString(getLang("42600010", getLang("42600011")))
    else
        self.ui.m_text2:setString(getLang("42600010", CC_CMDITOA(self.ctrl.rank)))
    end

    if self.ctrl.knightRank <= 0 then
        self.ui.m_text4:setString(getLang("42600010", getLang("42600011")))
    else
        self.ui.m_text4:setString(getLang("42600010", CC_CMDITOA(self.ctrl.knightRank)))
    end

    self.ui.m_rewardNode:removeAllChildren()
    if self.ctrl.knightBoxes and #self.ctrl.knightBoxes > 0 then
        local view = Drequire("game.CommonPopup.CommonProgressView").create(self.ctrl.knightBoxes, 600)
        if view then
            self.ui.m_rewardNode:addChild(view)
        end
    end
end

function MainNode:initSpine()
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")
    
    local skin_file = rootPath .. "sk_jiaren.atlas" 
    local skin_json = rootPath .. "sk_jiaren.json"
    if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) 
        then
        local spineObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
        if spineObj then
            spineObj:setAnimation(0, "all", true)
            self.ui.m_spineNode:addChild(spineObj)
        end
    end
end

function MainNode:initAvatar()
    -- local castle_id = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "beauty_guard_avatar", "k7") or ""
	-- if castle_id == "" then
	-- 	self.ui.m_showAvatarNode:setVisible(false)
	-- else		
	-- 	local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",castle_id,"icon")..".png"
	-- 	local spr = CCLoadSprite:createSprite(iconName,RewardTypeConfig.R_GOODS)
	-- 	self.ui.m_avatarIcon:addChild(spr)
	-- 	local params = {}
	-- 	--params.tblParticles = self:getItemParticle(itemData.itemId,itemData.type)
	-- 	params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
	-- 	params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
	-- 	params.isCreateNewParNode = true
	-- 	params.scale =1
	-- 	self.ui.m_avatarIcon:addChild(createParticlesNode(params))
    -- end
    
    local xmlData = CCCommonUtilsForLua:getGroupByKey("beauty_guard_statue")

    local function sort(s1, s2) return atoi(s1.p) < atoi(s2.p) end

    if not xmlData or table_is_empty(xmlData) then
        self.ui.m_showAvatarNode:setVisible(false)
    else
        local skinData = {}
        for id, data in ipairs4ScatteredT(xmlData) do
            table.insert(skinData, data)
        end

        table.sort(skinData, sort)

        local goods_id = skinData[1].goods_id
        local path = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", goods_id, "icon")
		local icon = CCLoadSprite:createSprite(path .. ".png",CCLoadSpriteType.CCLoadSpriteType_GOODS)
        self.ui.m_avatarIcon:addChild(icon)
        
		local params = {}
		params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
		params.tblPositions = {cc.p(0,0), cc.p(0,0), cc.p(0,0)}
		params.isCreateNewParNode = true
		params.scale = 1
		self.ui.m_avatarIcon:addChild(createParticlesNode(params))
    end

end

function MainNode:onEnterFrame()
    local now = getTimeStamp()
    if self.ctrl.sendMultEndTime > now then
        self.ui.m_flowerBtn:setEnabled(true)
        self.ui.m_helpBtn:setEnabled(true)
        self.ui.m_timeText:setString(getLang("42600043", format_time(self.ctrl.sendMultEndTime - now)))
    elseif self.ctrl.sendEndTime > now then
        self.ui.m_flowerBtn:setEnabled(true)
        self.ui.m_helpBtn:setEnabled(true)
        self.ui.m_timeText:setString(getLang("42600004", format_time(self.ctrl.sendEndTime - now)))
    elseif self.ctrl.endTime > now then
        self.ui.m_flowerBtn:setEnabled(false)
        self.ui.m_helpBtn:setEnabled(false)
        self.ui.m_timeText:setString(getLang("52145731", format_time(self.ctrl.endTime - now)))
    else
        self.ui.m_flowerBtn:setEnabled(false)
        self.ui.m_helpBtn:setEnabled(false)
        self.ui.m_timeText:setString(getLang("42600005"))
    end
end

function MainNode:initUI()
    dump("override me if necessary")
end

function MainNode:reqData()
    self.ctrl:getMainData()
end

function MainNode:onEnter()
    self:onEnterFrame()
    self:reqData()

    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.refreshNode, "MSG.FLOWER.TOP")
end

function MainNode:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "MSG.FLOWER.TOP")
end

function MainNode:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("10200294"))
    PopupViewController:addPopupView(view)
end

function MainNode:onClickFlower()
    if not GlobalData:call("getPlayerInfo"):call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("133032"))
        return
    end

    local view = Drequire("game.flower.FlowerMemberView"):create()
    PopupViewController:addPopupInView(view)
end

function MainNode:onClickNo1()
    self:showPlayer(1)
end

function MainNode:onClickNo2()
    self:showPlayer(2)
end

function MainNode:onClickNo3()
    self:showPlayer(3)
end

function MainNode:showPlayer(index)
    if self.ctrl.top3Arr[index] then
        -- local dict = CCDictionary:create()
        -- dict:setObject(CCString:create("GeneralsPopupView"), "name")
        -- dict:setObject(CCString:create(self.ctrl.top3Arr[index].uid), "uid")
        -- LuaController:call("openPopViewInLua", dict)
        self.ctrl:openSendView(self.ctrl.top3Arr[index])
    end
end

function MainNode:onClickShowAvatar()
    -- local view = Drequire("game.activity.BattlePassNew.BattlePassAvatarPreView"):create("beauty_guard_avatar")
    local view = Drequire("game.flower.FlowerAvatarPreView").new()
    PopupViewController:addPopupView(view)
end

function MainNode:onClickSearch()
    local view = Drequire("game.flower.FlowerSearchView"):create()
    PopupViewController:addPopupView(view)
end

function MainNode:onClickHelp()
    local now = getTimeStamp()
    local mineUid = PlayerInfoController:getUid()
    local shareKey = "FlowerShareTime" .. mineUid
    local nextShareTime = CCUserDefault:sharedUserDefault():getIntegerForKey(shareKey, 0)
    if now > nextShareTime then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local name = playerInfo:getProperty("name")
        local pic      = playerInfo:getProperty("pic")
        local picVer   = playerInfo:getProperty("picVer")
        local picfraId = playerInfo:getProperty("picfraId")
        
        local data = {}
        table.insert(data, mineUid)
        table.insert(data, name)
        table.insert(data, self.ctrl.beauty)
        table.insert(data, pic)
        table.insert(data, picVer)
        table.insert(data, picfraId)
        self.ctrl:notifyHelp(data, true)

        local cd = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "beauty_guard_para", "k2")
        CCUserDefault:sharedUserDefault():setIntegerForKey(shareKey, now + atoi(cd))
        CCUserDefault:sharedUserDefault():flush()
    else
        local remain = nextShareTime - now
        YesNoDialog:call("showTimeWithDes", getLang("173295"), getLang("108659"), remain)
    end
end

return MainNode