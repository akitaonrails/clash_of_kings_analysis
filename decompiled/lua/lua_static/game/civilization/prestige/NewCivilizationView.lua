local pregressWidth = 345
local NewCivilizationView = class("NewCivilizationView", function() return PopupBaseView:call("create") end)

local NewCivilizationCell = class("NewCivilizationCell",
	function (  )
		return cc.TableViewCell:create()
	end
)

NewCivilizationView.__index = NewCivilizationView

function NewCivilizationView:create()
    local ret = NewCivilizationView.new()
    if ret:initView() == false then
        return nil
    end
    return ret
end

function NewCivilizationView:initView(  )

    if self:init(true,1) == false then
        return false
    end

	if FunOpenController:isUnlock("fun_popularity", true) == false then
		return false
	end
    local winsize = cc.Director:getInstance():getIFWinSize()
    dump( winsize,"NewCivilizationView:initView")
    -- self.m_listTableView:setAnchorPoint(cc.p(0.5, 1))
    local extHeight = self:getExtendHeight()
    if (self:init(true, 0)) then
		self:setIsHDPanel(true)
		local proxy = cc.CCBProxy:create()
		local ccbUri = "NewCivilizationView.ccbi"
		local node = CCBReaderLoad(ccbUri, proxy, self)
		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)
		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			-- elseif event == "cleanup" then
			-- 	self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)

	    if CCCommonUtilsForLua:isIosAndroidPad() then
	    	self.m_downNode:setPositionY(self.m_downNode:getPositionY()-extHeight)
	    	self.m_pColorLayer:setContentSize(winsize.width,winsize.height/1.8-610)
	    	-- self.m_pColorLayer:setContentSize(winsize.width,100)
        --iphoneX适配
        else
            if CCCommonUtilsForLua:call("checkBeIphoneX") then
                self.m_downNode:setPositionY(self.m_downNode:getPositionY()-extHeight)
                -- self.m_pNode_sprite:setScaleY(1.2)
            else
                self.m_downNode:setPositionY(self.m_downNode:getPositionY()-extHeight)
                self.m_pColorLayer:setContentSize(winsize.width,winsize.height-610)
            end
            -- local m_bgNode
            local wp = self.m_pNode_sprite:convertToWorldSpace(cc.p(0, 0))
            self.m_pNode_sprite:setPositionY(self.m_pNode_sprite:getPositionY() - wp.y - extHeight)
            CCCommonUtilsForLua:call("makeBG", self.m_pNode_sprite, cc.size(640, wp.y + extHeight), "technology_09.png")
	    end
        self.m_titleName:setString(getLang("190405"))
	    -- self:setTitleName(getLang("190405"))
	    -- CCLoadSprite:call("doResourceByCommonIndex",105, true)
	    -- CCLoadSprite:call("doResourceByCommonIndex",520, true)
	    local curPrestige = CivilizationController:getCivilizationPrestige()
	    local curCivType = CivilizationController:getCivilizationType()
	    -- self.m_titleTxt:setString(getLang("190405"))
	    self.m_pointLabel:setString(getLang("190365",CC_CMDITOA(curPrestige)))
	    self.m_civiNameLabel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType()))
	    self.m_nextTextLabel:setString(getLang("5530076"))
	    self.m_shopLabel:setString(getLang("190368"))
	    self.m_detailLabel:setString(getLang("190366"))
	    self.m_donateLabel:setString(getLang("190369"))
	    self.m_changeLabel:setString(getLang("5530261"))

	    if curCivType ~= 0 then
	        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
	        -- 声望等级数据
	        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
	        if data then 
	            if data.value then
                    local str =string.join("",getLang(data.dialog),getLang(data.value)," (lv.",tostring(level),")")
                    self.m_levelLabel:setString(str)
	            else
                    local str =string.join("",getLang(data.dialog)," (lv.",tostring(level),")")
                    self.m_levelLabel:setString(str)
	            end
	            
	            if data.icon then
	                local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
	                if (ret) then
	                    self.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon..".png"))
	                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_iconSprite, 64, true)
	                end
	            end
	        end
	        self.m_buffData = CivilizationController:getCivilizationBuffByLevel(curCivType, level) or {}
	       

            self.m_levelCount:setString(level)

            local levelCount =tonumber(level)
            --
            if levelCount>=0 and levelCount<=5 then   --白         
                self.m_levelLabel:setColor(cc.c3b(255, 255, 255))
            elseif levelCount>=6 and levelCount<=11 then  --绿
                self.m_levelLabel:setColor(cc.c3b(132, 233, 170))
            elseif levelCount>=12 and levelCount<=17 then   --蓝
                self.m_levelLabel:setColor(cc.c3b(61, 164, 198))
            elseif levelCount>=18 and levelCount<=23 then   --紫
                self.m_levelLabel:setColor(cc.c3b(156, 100, 174))
            elseif levelCount>=24 and levelCount<=29 then   --橙
                self.m_levelLabel:setColor(cc.c3b(208, 124, 68))
            elseif levelCount == 30 then    --金
                self.m_levelLabel:setColor(cc.c3b(255, 226, 65))
            end
	        
	        self:setHead()
	        self:setProgress()
	        self:setAnimation(curCivType)
	        self:setParticle(curCivType)
	        MyPrint("999999", curCivType)
	        if curCivType == 1 then
	            self.m_iconBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "prestige_icon_bg_dragon.png"))
	            self.m_dragonBg:setVisible(true)
	            self.m_vikingBg:setVisible(false)
	            self.m_jpBg:setVisible(false)
	            self.m_cnBg:setVisible(false)
                self.m_arabBg:setVisible(false)
	            self.m_pColorLayer:setColor(cc.c3b(71,61,44))
	        elseif curCivType == 2 then
	            self.m_iconBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "prestige_icon_bg_viking.png"))
	            self.m_dragonBg:setVisible(false)
	            self.m_vikingBg:setVisible(true)
	            self.m_jpBg:setVisible(false)
	            self.m_cnBg:setVisible(false)
                self.m_arabBg:setVisible(false)
	            self.m_pColorLayer:setColor(cc.c3b(29,43,49))
	        elseif curCivType == 3 then
	            self.m_iconBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "prestige_icon_bg_yamato.png"))
	            self.m_dragonBg:setVisible(false)
	            self.m_vikingBg:setVisible(false)
	            self.m_jpBg:setVisible(true)
	            self.m_cnBg:setVisible(false)
                self.m_arabBg:setVisible(false)
	            self.m_pColorLayer:setColor(cc.c3b(57,37,37))
	        elseif curCivType == 4 then
	            self.m_iconBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "prestige_icon_bg_china.png"))
	            self.m_dragonBg:setVisible(false)
	            self.m_vikingBg:setVisible(false)
	            self.m_jpBg:setVisible(false)
	            self.m_cnBg:setVisible(true)
                self.m_arabBg:setVisible(false)
	            self.m_pColorLayer:setColor(cc.c3b(65,36,36))
            elseif curCivType == 5 then
                self.m_iconBgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", "prestige_icon_bg_arab.png"))
                self.m_dragonBg:setVisible(false)
                self.m_vikingBg:setVisible(false)
                self.m_jpBg:setVisible(false)
                self.m_cnBg:setVisible(false)
                self.m_arabBg:setVisible(true)
                self.m_pColorLayer:setColor(cc.c3b(64,73,55))
	        end
	    end

        self.m_levelCount:setColor(cc.c3b(184,172,132))

	    
	    local function touchHandle( eventType, x, y )
	        if eventType == "began" then
	            return self:onTouchBegan(x, y)
	        elseif eventType == "moved" then
	        else
	            self:onTouchEnded(x, y)
	        end
	    end
	    self:registerScriptTouchHandler(touchHandle)
	    self:setTouchEnabled(true)

	    
	    self.m_tableView = cc.TableView:create(self.m_listNode:getContentSize())
	    local posY = self.m_tableView:getPositionY()
	    if not CCCommonUtilsForLua:isIosAndroidPad() then 
		    self.m_tableView:setViewSize(cc.size(winsize.width, 250.0+extHeight-280))
		    self.m_tableView:setPositionY(posY+250-self.m_tableView:getViewSize().height-2)

		else

		end
        self.m_lineSprite:setPositionY(self.m_tableView:getPositionY())
		self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
		self.m_tableView:setDelegate()
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
		self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
		self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
		self.m_listNode:addChild(self.m_tableView)


	    return true
	end
	return false
end

function NewCivilizationView:setAnimation(curCivType)
    local aniName = "animation"
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = ""
    local atlas =  ""
    if curCivType == 1 then
        json = dpath .. "longyi.json"
        atlas = dpath .. "sk_Civilization_1_face.atlas"
    elseif curCivType == 2 then
        json = dpath .. "weijing.json"
        atlas = dpath .. "sk_Civilization_2_face.atlas"
    elseif curCivType == 3 then
        json = dpath .. "dahe.json"
        atlas = dpath .. "sk_Civilization_3_face.atlas"
    elseif curCivType == 4 then
        json = dpath .. "huaxia.json"
        atlas = dpath .. "sk_Civilization_4_face.atlas"
    elseif curCivType == 5 then --阿拉伯
        json = dpath .. "arab.json"
        atlas = dpath .. "sk_Civilization_5_face.atlas"
    end
    if cc.FileUtils:getInstance():isFileExist(json) == false or cc.FileUtils:getInstance():isFileExist(atlas) == false then 
        return
    end
    
    self.animationObj1 = IFSkeletonAnimation:call("create", json, atlas)
    self.animationObj2 = IFSkeletonAnimation:call("create", json, atlas)
    -- self.animationObj2 = IFSkeletonAnimation:call("create", "Spine/huaxia.json", "Spine/huaxia.atlas")
    if self.animationObj1 then 
        self.animationObj1:setPosition(0,-30)

        if curCivType == 5 then 
            self.m_arabRightAniNode:addChild(self.animationObj1)
        else
            self.m_rightAniNode:addChild(self.animationObj1)
        end
        
        self.animationObj1:setAnimation(0, tostring(aniName), false)
    end
    if self.animationObj2 then 
        self.animationObj2:setPosition(0,-30)

        if curCivType == 5 then 
            self.m_arabLeftAniNode:addChild(self.animationObj2)
        else
            self.m_leftAniNode:addChild(self.animationObj2)
        end

        self.animationObj2:setAnimation(0, tostring(aniName), false)
    end

end

function NewCivilizationView:setHead()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.m_headNode:removeAllChildren()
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
        self.m_headNode:addChild(clip_node)
    end
end

function NewCivilizationView:setData()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    self.m_pointLabel:setString(getLang("190365",CC_CMDITOA(curPrestige)))
    local curCivType = CivilizationController:getCivilizationType()
    if curCivType ~= 0 then
        -- self:setFlags(curCivType)
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        -- 声望等级数据
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then 
            if data.value then
                local str =string.join("",getLang(data.dialog),getLang(data.value)," (lv.",level,")")
                self.m_levelLabel:setString(str)

            else
                local str =string.join("", getLang(data.dialog)," (lv.",level,")")
                self.m_levelLabel:setString(str)

            end
            -- local color = CivilizationController:getTitleColorByLevel(tonumber(level))
            -- self.m_levelLabel:setColor(color)
            if data.icon then
                local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon..".png")
                if (ret) then
                    self.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", data.icon..".png"))
                    CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_iconSprite, 64, true)
                end
            end
        end
        self.m_buffData = CivilizationController:getCivilizationBuffByLevel(curCivType, level) or {}
    end
end


function NewCivilizationView:setProgress()
    local scoreMax = 0
    local percent = 0
    local reputationData = CivilizationController:getReputationGroup()
    local curScore = CivilizationController:getCivilizationPrestige()
    local curData = CivilizationController:getReputationLevelDatabyPoint(curScore)
    if curData.reputation_level == reputationData[#reputationData].reputation_level then
        -- 最后一档，默认为全
        scoreMax = curData.min_point
        percent = 1
    elseif curData.reputation_level == reputationData[1].reputation_level then
        scoreMax = curData.max_point
        percent = 0
    else
        scoreMax = curData.max_point
        percent = (curScore) / (curData.max_point)
    end
    if percent < 0 then 
        percent = 0
    end
    MyPrint("NewCivilizationView:setProgress", percent)
    self.m_curPointLabel:setString(CC_CMDITOA(curScore) .."/"..CC_CMDITOA(scoreMax))
    tolua.cast(self.m_progress, "cc.ProgressTimer")
    self.m_progress:setPercentage(percent*100)
end

function NewCivilizationView:setParticle(curCivType)
    if curCivType == 1 then
        local par1 = ParticleController:call("createParticle", "shengwanghuoyan")
        self.m_drPaticleNode:addChild(par1)
    elseif curCivType == 2 then
        local par1 = ParticleController:call("createParticle", "shengwang_snow_front")
        local par2 = ParticleController:call("createParticle", "shengwang_snow_back")
        self.m_vkPaticleNode1:addChild(par1)
        self.m_vkPaticleNode2:addChild(par2)
    elseif curCivType == 3 then
        local par1 = ParticleController:call("createParticle", "shengwangyinghua")
        self.m_jpPaticleNode:addChild(par1)
    end
end

function NewCivilizationView:cellSizeForTable( table, idx )
	return 854.0, 63.0
end

function NewCivilizationView:tableCellAtIndex( table, idx )

	if idx >= #self.m_buffData then return end
	local cell = table:dequeueCell()
	if cell then 
		cell:setData(self.m_buffData[idx+1], idx)
	else
		cell = NewCivilizationCell.create(self.m_buffData[idx+1])
	end
	return cell
end


function NewCivilizationView:numberOfCellsInTableView( table )
	return #self.m_buffData
end



function NewCivilizationView:onTouchBegan(x, y)
    return true
end

function NewCivilizationView:onTouchEnded(x, y)
    if isTouchInside(self.m_buffMoreSprite, x, y) then
        self:onClickBuffMore()
    elseif isTouchInside(self.m_plusSprite, x, y) then
        self:onGetMorePresClick()
    elseif isTouchInside(self.m_changeSprite, x, y) then
        self:onChangeClick()
    elseif isTouchInside(self.m_shopSprite, x, y) then
        self:onShopButtonClick()
    elseif isTouchInside(self.m_detailSprite, x, y) then
        self:onDetailButtonClick()
    elseif isTouchInside(self.m_donateSprite, x, y) then
        self:onDonateButtonClick()
    elseif isTouchInside(self.m_civiMoreSprite, x, y) then
        self:onSubViewButtonClick()
    end
end




function NewCivilizationView:onClickBuffMore()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local curCivType = CivilizationController:getCivilizationType()
    local view = Drequire("game.civilization.prestige.CivilizationPrestigeBuffView"):create(curCivType, curPrestige)
    PopupViewController:call("addPopupView", view)
end

function NewCivilizationView:onGetMorePresClick()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local view = ItemGetMethodView:create("500001")
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function NewCivilizationView:onShopButtonClick()
    local view = Drequire("game.civilization.prestige.CivilizationShopView").create()
    PopupViewController:addPopupInView(view)
end

function NewCivilizationView:onDetailButtonClick(  )
    local CivilizationDetailView = Drequire("game.civilization.prestige.CivilizationDetailView")
    local view = CivilizationDetailView:create()
    PopupViewController:addPopupInView(view, true)
end

function NewCivilizationView:onDonateButtonClick()
    local CivilizationDonateView = Drequire("game.civilization.prestige.CivilizationDonateView")
    local view = CivilizationDonateView:create()
    PopupViewController:addPopupInView(view, true)
end

function NewCivilizationView:onChangeClick()
    local curCivType = CivilizationController:getCivilizationType()
    -- require("game.civilization.raceSetting.RaceSettingView_new")
    --【Awen】是否使用新选文明界面
    if CCCommonUtilsForLua:isFunOpenByKey("new_civilization_choose") then
        local view = Drequire("game.civilization.race2.RaceSettingView2"):create(0, curCivType)
        PopupViewController:call("addPopupView", view)
    else
        local view = Drequire("game.civilization.raceSetting.RaceSettingView_new"):create(0, curCivType)
        PopupViewController:call("addPopupView", view)
    end
end

function NewCivilizationView:onHelpButtonClick()
    LuaController:call("showFAQ","45269")
end

function NewCivilizationView:onSubViewButtonClick(  )
    local view = Drequire("game.civilization.prestige.NewCivilizationPopupView"):create()
    PopupViewController:addPopupView(view)
end

function NewCivilizationView:onEnter()
	
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  ) self:onEnterFrame() end, 2.6666, false))
    self:setData()
    self:setProgress()
    self.m_tableView:reloadData()

    CivilizationController:getPrestigeDonateInfo()
end

function NewCivilizationView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function NewCivilizationView:onEnterFrame(  )
    local aniName = "animation"
    if self.animationObj1 then
        self.animationObj1:setAnimation(0, tostring(aniName), false)
    end
    if self.animationObj2 then
        self.animationObj2:setAnimation(0, tostring(aniName), false)
    end
end

------------------------

function NewCivilizationCell.create(data)
	local node = NewCivilizationCell.new()
	if (node:initNode(data)) then
		return node
	end
	return nil
end

function NewCivilizationCell:initNode(data)
	-- self:setIsHDPanel(true)
	local proxy = cc.CCBProxy:create()
   	local ccbiUrl = "NewCivilizationCell.ccbi"
   	local node = CCBReaderLoad(ccbiUrl, proxy, self)
   	if node == nil then 
   		MyPrint("NewCivilizationCell loadccbi error")
   		return false
   	end
   	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		-- elseif event == "cleanup" then
		-- 	self:cleanup()
		end
	end
	node:registerScriptHandler(onNodeEvent)
   	self:addChild(node)

   	self:setData(data)
   	return true
end

function NewCivilizationCell:setData(data)
	self.m_info = data
	self.m_idx = idx
	if self.m_info.effectValue and self.m_info.dialog then
		self.m_desLabel:setString(getLang(self.m_info.effect_dialog, self.m_info.effectValue))
		local ret = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(self.m_info.effect_icon..".png")
		if ret then
			self.m_iconSprite:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_info.effect_icon..".png"))
		end
	end
end


function NewCivilizationCell:onEnter()

end
   
function NewCivilizationCell:onExit()
end



------------------------

return NewCivilizationView


