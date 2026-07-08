local pregressWidth = 540
local iconWidth = 130
local civilIconWidth = 80
-------------------------------------------- CivilizationCell Start --------------------------------------------
local CivilizationCell = class("CivilizationCell", function()
    return cc.Layer:create()
end)

function CivilizationCell:create(idx)
    local ret = CivilizationCell.new()
    Drequire("game.civilization.prestige.CivilizationCell_ui"):create(ret)
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function CivilizationCell:initView(idx )
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self.ui.node_desc:setVisible(false)
    self.guideKey = ""
    return true
end

function CivilizationCell:getGuideNode(key)
    if key == "Civilization_guide1" then
        self.guideKey = key
        if CCCommonUtilsForLua:isIosAndroidPad() then
            return self.ui.m_guideNode11
        else
            return self.ui.m_guideNode1
        end
    elseif key == "Civilization_guide2" then
        self.guideKey = key
        if CCCommonUtilsForLua:isIosAndroidPad() then
            return self.ui.m_guideNode22
        else
            return self.ui.m_guideNode2
        end
    elseif key == "Civilization_guide3" then
        self.guideKey = key
        if CCCommonUtilsForLua:isIosAndroidPad() then
            return self.ui.m_guideNode33
        else
            return self.ui.m_guideNode3
        end
    end
    return nil
end

function CivilizationCell:refreshCell(info , idx)
	self.m_data = info
	if self.m_data then
	    if tonumber(self.m_data) == 0 then
	    	self:setTitleData()
	    else 
	    	self:setCellData()
	    end
	end
end

function CivilizationCell:onEnter()
    if self.m_data then
        if tonumber(self.m_data) == 0 then
            self:setTitleData()
            self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
            self:update(0)
        else 
            self:setCellData()
        end
    end
end

function CivilizationCell:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function CivilizationCell:update(dt)
    local percent = DynamicUpdateController:call("GetSingle"):call("GetProgress")
    if percent then
        if percent >= 0 and percent < 100 then
            self.ui.m_loadLabel:setString(getLang("5530050" , percent))
        elseif percent >= 100 then
            if self.m_entryId then
                self:getScheduler():unscheduleScriptEntry(self.m_entryId)
                self.m_entryId = nil
            end
        end
    end
end

function CivilizationCell:setProgressLabel(text)
    -- self.ui.m_progressLabel:setString(text)
    if not self.m_progressLabel1 then
        local function createLabel(baseNode, x, y)
            local buffContent = cc.Label:createWithSystemFont("", "Helvetica", 20, cc.size(0.0,0))
            if x == 0 and y == 0 then
                buffContent:setColor(cc.c3b(255, 255, 255))
            else
                buffContent:setColor(cc.c3b(0, 0, 0))
            end
            baseNode:addChild(buffContent)
            buffContent:setPosition(cc.p(x, y))
            return buffContent
        end

        self.m_progressLabel2 = createLabel(self.ui.m_progressLblNode, 2, 2)
        self.m_progressLabel3 = createLabel(self.ui.m_progressLblNode, -2, -2)
        self.m_progressLabel4 = createLabel(self.ui.m_progressLblNode, -2, 2)
        self.m_progressLabel5 = createLabel(self.ui.m_progressLblNode, 2, -2)
        self.m_progressLabel1 = createLabel(self.ui.m_progressLblNode, 0, 0)
    end

    for i = 1, 5 do
        self["m_progressLabel"..i]:setString(text)
    end
end

function CivilizationCell:getProgressPercent( score )
    local scoreMax = 0

    -- 显示逻辑，整条为大等级，显示label为： 经验值/大等级的最后经验，所以需要大等级最后经验
    local reputationData = CivilizationController:getReputationGroup()
    local curData = CivilizationController:getReputationLevelDatabyPoint(score)
    if curData.reputation_level == reputationData[#reputationData].reputation_level then
        -- 最后一档，默认为全
        scoreMax = curData.min_point
        percent = 1
    elseif curData.reputation_level == reputationData[1].reputation_level then
        scoreMax = curData.max_point
        percent = 0
    else
        scoreMax = curData.max_point
        percent = (score) / (curData.max_point)
    end
    -- local curGroupLevel = tonumber(curData.reputation_group)
    -- local newGroupData = {}
    -- if curGroupLevel == -1 then
    --     percent = 0
    --     scoreMax = 0
    -- elseif curGroupLevel == tonumber(reputationData[#reputationData].reputation_group) then
    --     percent = 1
    --     scoreMax = curData.min_point
    -- else
    --     local scoreMin = 0
    --     for _, data in pairs(reputationData) do
    --         local groupLevel = tonumber(data.reputation_group)
    --         if groupLevel == curGroupLevel then
    --             -- 当前等级的
    --             if scoreMax < data.max_point then
    --                 scoreMax = data.max_point
    --             end
    --         end
    --     end
    --     percent = ((curData.reputation_level%6) + (score - curData.min_point)/(curData.max_point - curData.min_point))/6
    -- end
    -- self.ui.m_progressLabel:setString(score.."/"..scoreMax)
    self:setProgressLabel(CC_CMDITOA(score) .."/"..CC_CMDITOA(scoreMax))

    return percent
end
function CivilizationCell:getCivilTitle( score )
    local curData = CivilizationController:getReputationLevelDatabyPoint(score)

	local title = ""
    if curData then
        if curData.value then
            title =  getLang(curData.dialog) .. getLang(curData.value)
        else
            title =  getLang(curData.dialog)
        end
    end
	return title
end
function CivilizationCell:setTitleData(  )
	self.ui.m_moveNode:setVisible(true)
	self.ui.m_cellNode:setVisible(false)

    self.ui.spr_cellBg:setPreferredSize(cc.size(640, 150 * math.max( 0, CivilizationController:getCivilizationNum() - 1 )))
    self.ui.m_nameLabel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType()))
    local color = CivilizationController:getCivilizationColorByType(CivilizationController:getCivilizationType())
    self.ui.m_nameLabel:setColor(color)
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.ui.m_picNode:removeAllChildren()
    local picPath = playerInfo:getProperty("pic")
    if (picPath == "") then
        picPath = "g044.png"
    else
        picPath = picPath .. ".png"
    end

    local spriteFrame = nil
    local picVer = playerInfo:getProperty("picVer")
    local headNode = cc.Node:create()
    if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
        self.m_headImgNode = HFHeadImgNode:call("create")
        local uid = playerInfo:getProperty("uid")
        local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
        self.m_headImgNode:call("initHeadImgUrl2", headNode, picUrl, 1.0, iconWidth, true)
    end
    local urlIcon = headNode:getChildByTag(10)
    local scale = 1
    if urlIcon then
        spriteFrame = urlIcon:getSpriteFrame()
    end

    if not spriteFrame then
        spriteFrame = CCLoadSprite:call("getSF", picPath)
    else
        local size = spriteFrame:getRect()
        scale = 136/size.width
    end
    if spriteFrame then
        local clip_node = IFRoundSprite:call("createWithSpriteFrame", spriteFrame, 70*(cc.Director:getInstance():getIFWinSize().width/640.0))
        clip_node:setScale(scale)
        self.ui.m_picNode:addChild(clip_node)
    end

    local curPrestige = CivilizationController:getCivilizationPrestige()
    local curCivType = CivilizationController:getCivilizationType()
    self.ui.m_numLabel:setString(getLang("190365",CC_CMDITOA(curPrestige)))
    self.ui.m_allNumLabel:setString(getLang("190367" , CC_CMDITOA(CivilizationController:getCivilizationScore())))
    self.ui.m_otherLabel:setString(getLang("190374"))
    self.ui.m_prestigeTip:setString(getLang("5530076"))
    -- self.ui.m_prestigeLabel:setString(self:getCivilTitle(curPrestige))
    local iconName , civilName , civilDesc = self:getCivilData(curCivType)
    iconName = iconName .. ".png"
    local spr = CCLoadSprite:createSprite(iconName)
    self.ui.node_curCivilIcon:removeAllChildren()
    self.ui.node_curCivilIcon:addChild(spr)
    CCCommonUtilsForLua:setSpriteMaxSize(spr, 30, true)

    --pregress
    local nodesize = self.ui.node_progressSize:getContentSize()
    self.ui.node_progressSize:removeAllChildren()
    self.m_clipNode = CCClipNode:call("create", nodesize.width, nodesize.height)
    self.m_clipNode = tolua.cast(self.m_clipNode, "cc.Node")
    self.m_clipNode:setAnchorPoint(ccp(0, 0))
    self.ui.node_progressSize:addChild(self.m_clipNode)

    local barName = "Research_jingdutiao.png"
    local bar = CCLoadSprite:call("createSprite", barName)
    bar:setAnchorPoint(ccp(0, 0))
    bar:setPosition(ccp(0, 0))
    self.m_clipNode:addChild(bar)
    local bar1 = CCLoadSprite:call("createSprite", barName)
    bar1:setFlipX(true)
    bar1:setAnchorPoint(ccp(0, 0))
    bar1:setPosition(ccp(271, 0))
    self.m_clipNode:addChild(bar1)

    local scoreX = self:getProgressPercent(CivilizationController:getCivilizationPrestige())
    self.m_clipNode:setContentSize(cc.size( scoreX * pregressWidth, 60))

    self.ui.m_buffBaseNode:removeAllChildren()
    local buffText = ""
    if curCivType ~= 0 then
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        -- 声望等级数据
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then
            if data.value then
                self.ui.m_prestigeLabel:setString(getLang(data.dialog) .. getLang(data.value))
            else
                self.ui.m_prestigeLabel:setString(getLang(data.dialog))
            end
            --color
            local curPrestige = CivilizationController:getCivilizationPrestige()
            local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
            local color = CivilizationController:getTitleColorByLevel(tonumber(level))
            self.ui.m_prestigeLabel:setColor(color)

            if data.icon then
                local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
                if (ret) then
                    self.ui.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon..".png"))
                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 64, true)
                end
            end

            local behaviorData = CivilizationController:getCivilizationBehaviorLimit()
            -- local text = (behaviorData[curCivType] or "0").."/"..(data.action_limit or 0)
            -- self.ui.m_presLimitLabel:setString(getLang("5530227", (behaviorData[curCivType] or "0"), tostring(data.action_limit or 0)))
            -- self.ui.m_presLimitLabel:setString(("@魏玉松"..text))
        end

        local buffData = CivilizationController:getCivilizationBuffByLevel(curCivType, level)
        if buffData == nil then
            return
        end

        local maxNum = #buffData
        self.ui.m_buffBaseNode:setPositionX(-140)
        local lineHeight = 30
        for index, buff in pairs(buffData) do
            local baseNode = cc.Node:create()
            self.ui.m_buffBaseNode:addChild(baseNode)
            --bg
            local sprBg = CCLoadSprite:createSprite("TreasureBoxItemBg.png")
            CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, lineHeight+4, true)
            baseNode:addChild(sprBg)
            local spr = CCLoadSprite:createSprite(buff.effect_icon..".png")
            CCCommonUtilsForLua:call("setSpriteMaxSize", spr, lineHeight, true)
            baseNode:addChild(spr)
            buffText = getLang(buff.effect_dialog, buff.effectValue)
            
            local buffContent = cc.Label:createWithSystemFont(buffText, "Helvetica", 20, cc.size(0.0,0))
            buffContent:setColor(cc.c3b(147, 122, 92))
            buffContent:setAnchorPoint(cc.p(0, 0.5))
            buffContent:setPositionX(40)
            baseNode:addChild(buffContent)
            baseNode:setPositionY(lineHeight * (index - maxNum/2 - 0.5))

            -- local textSize = buffContent:getContentSize()
            -- spr:setPositionX(-textSize.width * 0.5 - 35-5)
        end
    end
end

function CivilizationCell:setCellData(  )
	self.ui.m_moveNode:setVisible(false)
	self.ui.m_cellNode:setVisible(true)

	if self.m_data ~= 0 and self.m_data.civilization_prestige and self.m_data.civilization_type then
        local score = tonumber(self.m_data.civilization_prestige)
        local color = CivilizationController:getCivilizationColorByType(tonumber(self.m_data.civilization_type))
        self.ui.m_otherNameLabel:setColor(color)
        self.ui.m_otherNameLabel:setString(CivilizationController:getCivilizationNameByType(tonumber(self.m_data.civilization_type)))

        self.ui.m_otherNumLabel:setString(getLang("190365", CC_CMDITOA(score)))
        self.ui.m_otherAllNumLabel:setString(getLang("190364"))
        local curLevel = CivilizationController:getReputaTionLevelByPoint(tonumber(score))
        local color = CivilizationController:getTitleColorByLevel(curLevel)
        self.ui.m_otherAllNumTitleLabel:setColor(color)
        self.ui.m_otherAllNumTitleLabel:setString(self:getCivilTitle(score))
        local size = self.ui.m_otherAllNumLabel:getContentSize()
        self.ui.m_otherAllNumTitleLabel:setPositionX(size.width + self.ui.m_otherAllNumLabel:getPositionX() + 5)

        local levelData = CivilizationController:getReputationLevelDatabyLevel(curLevel)
        -- local text = self.m_data.periodic_limit .. "/"..(levelData.action_limit or 0)
        -- self.ui.m_otherPresLimitLabel:setString(getLang("5530227", self.m_data.periodic_limit, tostring((levelData.action_limit or 0))))
        -- self.ui.m_otherPresLimitLabel:setString(("@魏玉松"..text))

		local iconName , civilName , civilDesc = self:getCivilData(self.m_data.civilization_type)
		iconName = iconName .. ".png"
		local spr = CCLoadSprite:createSprite(iconName)
		self.ui.m_otherPicNode:removeAllChildren()
		self.ui.m_otherPicNode:addChild(spr)
		CCCommonUtilsForLua:setSpriteMaxSize(spr, civilIconWidth, true)

        self.m_desNameTxt = getLang(civilName)
        self.m_desContentTxt = getLang(civilDesc)

        if not self.ui.node_desc:getChildByTag(10) then
            local descNode = CommonItemDescNode:call("create", "", "", false)
            self.ui.node_desc:addChild(descNode)
            descNode:setTag(10)
            self.descNode = descNode
            descNode:setPosition(cc.p(200, 100))
        end
        
        self.ui.m_changeLabel:setString(getLang("5530053"))
	end
end

function CivilizationCell:getCivilData( civilType )
	local iconName = ""
	local civilName = ""
	local civilDesc = ""
	local xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    if not xmlData then
        MyPrint("CivilizationCell xmlData error !")
        return iconName , civilName , civilDesc
    end
    for k,v in pairs(xmlData) do  
        if tonumber(v.type) == tonumber(civilType) then
        	iconName = v.icon
        	civilName = v.name
        	civilDesc = v.desc
        	break
        end
    end  
	return iconName , civilName , civilDesc
end
function CivilizationCell:onTouchBegan(x, y)
    if self.guideKey ~= "" then
        if touchInside(self.ui.m_guideNode11, x, y) then
            return true
        elseif touchInside(self.ui.m_guideNode22, x, y) then
            return true
        elseif touchInside(self.ui.m_guideNode33, x, y) then
            return true
        end
    end

    if touchInside(self.ui.spr_bg , x , y) and tonumber(self.m_data) ~= 0 then
        self.ui.node_desc:setVisible(true)
        self.descNode:call("setItemNameAndContent", self.m_desNameTxt, self.m_desContentTxt)
        local size = self.descNode:getContentSize()
        self.descNode:setPositionY(size.height*0.7)
        return true
    end
end
function CivilizationCell:onTouchMoved(x, y)
    self.ui.node_desc:setVisible(false)
end
function CivilizationCell:onTouchEnded(x, y)
    if self.guideKey ~= "" then
        if touchInside(self.ui.m_guideNode11, x, y) or touchInside(self.ui.m_guideNode22, x, y) or touchInside(self.ui.m_guideNode33, x, y) then
            CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create(self.guideKey))
            return
        end
    end
    self.ui.node_desc:setVisible(false)
end

function CivilizationCell:onChangeButtonClick()
    -- CivilizationController:fireCommonEvent("openRaceSettingView")
    local select_type = 1
    if self.m_data and self.m_data.civilization_type then
        select_type = tonumber(self.m_data.civilization_type)
    end
    --【Awen】是否使用新选文明界面
    if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
        local view = Drequire("game.civilization.race2.RaceSettingView2"):create(0,select_type)
        PopupViewController:call("addPopupView", view)
    else
        myRequire("game.civilization.raceSetting.RaceSettingView_new")
        local view = RaceSettingView_new:create(0, select_type)
        PopupViewController:call("addPopupView", view)
    end
end

function CivilizationCell:onClickBuffMore()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local curCivType = CivilizationController:getCivilizationType()
    local view = Drequire("game.civilization.prestige.CivilizationPrestigeBuffView"):create(curCivType, curPrestige)
    PopupViewController:call("addPopupView", view)
end

function CivilizationCell:onGetMorePresClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create("500001")
    if view then
        PopupViewController:call("addPopupView", view)
    end
end
-------------------------------------------- CivilizationCell End --------------------------------------------

return CivilizationCell
