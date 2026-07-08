--[[
    英雄多卡池招募：卡池单元格
	2021.5.11	Awen
]]

local HeroRecruitCell = class("HeroRecruitCell", function() return cc.Layer:create() end )

function HeroRecruitCell:create()
    local ret = HeroRecruitCell.new()
    Drequire("game.hero.recruit.HeroRecruitCell_ui"):create(ret)
    return ret
end

function HeroRecruitCell:refreshCell(info, idx)
    self.data = info
    self.ui.m_labelTime:setString("")
    self.ui.m_labelTime2:setString("")
    self.ui.m_sprTime:setVisible(false)
    self.ui.m_sprTime2:setVisible(false)
    
    self.ui.m_btnCardPool:setVisible(false)
    local itemIcon = CCCommonUtilsForLua:call("getPropByIdGroup","goods",info.drawItem,"icon")
    local itemName = string.format("%s.png", itemIcon)
    local itemSf = CCLoadSprite:call("getSF", itemName)
    if itemSf then
        self.ui.m_sprCost1:setSpriteFrame(itemSf)
        self.ui.m_sprCost10:setSpriteFrame(itemSf)
        self.ui.m_sprCost100:setSpriteFrame(itemSf)
    end
    self:updateView()

    local data = info.data
    if data then
        self.ui.m_nodeAd:removeAllChildren()
        self.ui.m_nodeAd2:removeAllChildren()
        local nodeAd = nil
        if string.isNilOrEmpty(data.videoType) == false then
            nodeAd = Drequire('utils.commonAdNode'):create(atoi(data.videoType))
        end
    
        if data.uiType == "2" then
            self.ui.m_nodeSpe:setVisible(true)
            self.ui.m_nodeNormal:setVisible(false)
            local picName = string.format("%s.png", data.bgPic)
            local frame = utils.getSafeSpriteFrame( picName, 'HeroRecruit_101.png' )
            self.ui.m_sprAd:setSpriteFrame(frame)
    
            self.ui.m_labelTitle:setString(getLang(data.name))
            self.ui.m_sprGoods:setSpriteFrame(itemSf)

            self:refreshKeyItem()

            if nodeAd then
                self.ui.m_nodeAd:addChild(nodeAd)
            end
        else
            self.ui.m_nodeSpe:setVisible(false)
            self.ui.m_nodeNormal:setVisible(true)
            local frame = CCLoadSprite:call("getSF", string.format("%s.png", data.bgPic))
            self.ui.m_sprAd2:setSpriteFrame(frame)
            self.ui.m_labelTitle2:setString(getLang(data.name))
            self.ui.m_sprGoods2:setSpriteFrame(itemSf)
            
            if nodeAd then
                self.ui.m_nodeAd2:addChild(nodeAd)
            end
        end

        if self.data.data.uiType == "1" and self.data.drawItem == "212588" then
            LuaScriptGuideController:getInstance():addUI("HeroRecruit_INF_1", self.ui.m_btnRecruit1)
        end
    end

   
end

function HeroRecruitCell:updateWishHero(tbl)
    if not table.isNilOrEmpty(tbl) then
        if  tbl.isUpdateData and tbl.drawId == self.data.drawId then
            self.data.wishHeroId = tbl.wishHeroId
            self:refreshKeyItem()
        end
    end
end

function HeroRecruitCell:refreshKeyItem()
    local data = self.data.data
    local keyItem = data.keyItem
    if self:isCardPoolOpen() 
    and not string.isNilOrEmpty(self.data.wishPool) then
        self.ui.m_btnCardPool:setVisible(true)
        if self.data.wishHeroId ~= "-1" then
            keyItem = self.data.wishHeroId
        end     
    end

    if string.isNilOrEmpty(keyItem) == false then
        local itemList = {}
        for i,v in ipairs(string.split(keyItem, ";") or {}) do
            table.insert(itemList, {
                type = getRewardType(v),
                value = { id = v }
            })
        end
        self.ui.m_tableView:setTouchEnabled(#itemList > 5)
        self.ui:setTableViewDataSource("m_tableView", itemList)
    end
end

function HeroRecruitCell:getItemCount()
    local itemInfo = ToolController:call("getToolInfoByIdForLua",atoi(self.data.drawItem))
    return itemInfo and itemInfo:call("getCNT") or 0
end

function HeroRecruitCell:updateView(dict)
    local data = self.data.data
    if data then
        if dict then
            local param = dictToLuaTable(dict)
            if param.recruitId == self.data.drawId then
                self.data.curFree = param.curFree
                self.data.count = param.count
            end
        end
        local curFree = atoi(self.data.curFree)
        if curFree > 0 then
            self.ui.m_labelCost1:setVisible(false)
            self.ui.m_sprCost1:setVisible(false)
            self.ui.m_labelFree:setString(getLang("150939", self.data.curFree, self.data.totalFree))--150939=免费{0}/{1}
            self.ui.m_labelFree:setVisible(true)
            self.ui.m_sprRP:setVisible(true)
        else
            self.ui.m_labelCost1:setVisible(true)
            self.ui.m_labelCost1:setString("1")
            self.ui.m_sprCost1:setVisible(true)
            self.ui.m_labelFree:setVisible(false)
            self.ui.m_sprRP:setVisible(false)
        end
        local cost10 = math.max(0, 10 - curFree)
        self.ui.m_labelCost10:setString(tostring(cost10))
        
        local itemCount = CC_CMDITOA(self:getItemCount())
        if data.uiType == "2" then
            self.ui.m_labelGoodsCnt:setString(itemCount)
            if string.isNilOrEmpty(data.desc) then
                local count = atoi(data.maxDraw) - atoi(self.data.count)
                self.ui.m_labelDesc:setString(string.format("%s%d", _lang("169942"), count))--169942=今日剩余购买次数:
            else
                self.ui.m_labelDesc:setString(_lang(data.desc))
            end
        else
            self.ui.m_labelGoodsCnt2:setString(itemCount)
            if string.isNilOrEmpty(data.desc) then
                local count = atoi(data.maxDraw) - atoi(self.data.count)
                self.ui.m_labelDesc2:setString(string.format("%s%d", _lang("169942"), count))--169942=今日剩余购买次数:
            else
                self.ui.m_labelDesc2:setString(_lang(data.desc))
            end
        end
    end

    self:updatelButtonCost100()
end

function HeroRecruitCell:updateAfterBuy()
    self:updateView()
end

function HeroRecruitCell:updateSchedult()
    local now = getTimeStamp()
    if self.data.start <= now and now < self.data["end"] then
        local timeStr = CC_SECTOA(self.data["end"] - now)
        self.ui.m_labelTime:setString(timeStr)
        self.ui.m_labelTime2:setString(timeStr)
        if self.ui.m_sprTime:isVisible() == false then
            self.ui.m_sprTime:setVisible(true)
        end
        if self.ui.m_sprTime2:isVisible() == false then
            self.ui.m_sprTime2:setVisible(true)
        end
    else
        self.ui.m_labelTime:setString("00:00")
        self.ui.m_labelTime2:setString("00:00")
        self.ui.m_btnRecruit1:setVisible(false)
        self.ui.m_btnRecruit10:setVisible(false)
        self:closeScheduler()
    end
end

function HeroRecruitCell:onEnter()
    self:closeScheduler()
    if self.data and self.data.start ~= -1 and self.data["end"] ~= -1 then
        self.schedule = self:getScheduler():scheduleScriptFunc(function(dt) self:updateSchedult() end, 1, false)
    end
    registerScriptObserver(self, self.updateView, "HeroRecruitCell:updateView")
    registerScriptObserver(self, self.updateAfterBuy, PAYMENT_COMMAND_RETURN)
    gNotifierCenter:listen("HeroRecruitSetWishPool:refreshView", self.updateWishHero, self)
end

function HeroRecruitCell:onExit()
    self:closeScheduler()
    unregisterScriptObserver(self, "HeroRecruitCell:updateView")
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    gNotifierCenter:ignoreScope(self)
end

function HeroRecruitCell:closeScheduler()
    if self.schedule then
        self:getScheduler():unscheduleScriptEntry(self.schedule)
    end
end

function HeroRecruitCell:isCardPoolOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("draw_wish_hero")
end

-- 卡池
function HeroRecruitCell:onClickBtnCardPool()
    local view = Drequire('game.hero.recruit.HeroRecruitCardPoolView'):create(self.data)
    PopupViewController:addPopupView(view)
end

-- 预览
function HeroRecruitCell:onClickBtnPreview()
    if self.data and self.data.data and string.isNilOrEmpty(self.data.data.pool) == false then
        local view = Drequire('game.hero.recruit.HeroRecruitPreviewDialog').create(self.data.data.pool)
        PopupViewController:addPopupView(view)
    end
end

-- 概率
function HeroRecruitCell:onClickBtnRate()
    if self.data and string.isNilOrEmpty(self.data.drawId) == false then
        local view = Drequire('game.hero.recruit.HeroRecruitRateDialog').create("general_draw_new_main", self.data.drawId)
        PopupViewController:addPopupView(view)
    end
end

-- 招募1次
function HeroRecruitCell:onClickBtnRecruit1()
    self:doRecruit(self.ui.m_btnRecruit1, 1)
end

-- 招募10次 
function HeroRecruitCell:onClickBtnRecruit10()
    self:doRecruit(self.ui.m_btnRecruit10, 10)
end

-- 招募100次 
function HeroRecruitCell:onClickBtnRecruit100()
    self:doRecruit(self.ui.m_btnRecruit100,100,true)
end


function HeroRecruitCell:doRecruit(btn, recruitCount,isHundredContinuous)
    if nil == self.data or nil == self.data.data then
        return
    end

    local count = atoi(self.data.data.maxDraw) - atoi(self.data.count)
    if count < recruitCount then
        LuaController:flyHint("", "", getLang("683305"))--683305=本卡池的今日招募次数已用完
        return
    end

    btn:setEnabled(false)
    btn:stopAllActions()
    btn:runAction(cc.Sequence:create(
        cc.DelayTime:create(1),
        cc.CallFunc:create(function()
            btn:setEnabled(true)
        end)
    ))

    if self:getItemCount() + atoi(self.data.curFree) < recruitCount then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.data.drawItem)
        if view then
            PopupViewController:addPopupView(view)
        else
            LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
        end
        return
    end

    LogController:postEventLog("HeroRecruit", {TIME=getWorldTime(),MainId= self.data.data.id,Count = recruitCount })
    require("game.hero.recruit.HeroRecruitController").getInstance():reqRecruit({drawId = self.data.drawId, count = recruitCount},isHundredContinuous)
end

function HeroRecruitCell:getGuideNode( key )
    if string.isNilOrEmpty(key) or nil == self.data or nil == self.data.data then
        return nil
    end

    if self.data.data.uiType == "1" then
        if self.data.drawItem == "212587" and key == "LUA_luckdraw_n1" then      --普通招募卡
            return self.ui.m_btnRecruit1
        elseif self.data.drawItem == "212588" and key == "LUA_luckdraw_s1" then  --高级招募卡
            return self.ui.m_btnRecruit1
        end
    end
    return nil
end


function HeroRecruitCell:createAnimation()
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath .. "TBeffect.json"
	local atlas = rootPath .. "sk_HeroRecruitBtn.atlas"	
	if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
		 local animationObj = IFSkeletonAnimation:call("create", json, atlas)		
		if animationObj then			
			return animationObj
		end
	end
	return nil
end

function HeroRecruitCell:updatelButtonCost100()
    -- body
    local curFree = atoi(self.data.curFree) -- 这里还需要读表
    local   _num = self:getItemCount()
    local cost100 = math.max(0, 100 - curFree)

    local isHundredContinuous =  self.data   and  self.data.data.HundredContinuous and tonumber(self.data.data.HundredContinuous) == 1
   

    if  self.data and  tonumber( self.data.data.uiType ) == 1 then
        self.ui.m_pSpriteBtn1:setVisible(false)
        self.ui.m_pSpriteBtn2:setVisible(true)
    elseif self.data and  tonumber( self.data.data.uiType ) == 2 then
        self.ui.m_pSpriteBtn1:setVisible(true)
        self.ui.m_pSpriteBtn2:setVisible(false)
    end
  if  (isHundredContinuous) and cost100 <= _num and  CCCommonUtilsForLua:isFunOpenByKey("general_draw_new_100times") then
        self.ui.m_nodeRecruit100:setVisible(true)
        self.ui.m_labelCost100:setString(tostring(cost100))

        if not  self.btnSpine then 
           self.btnSpine = self:createAnimation()
           if self.btnSpine then 
                self.btnSpine:setScale(1.3)
                self.btnSpine:setAnimation(0, "animation", true)
                self.ui.m_pNodeSpine:addChild(self.btnSpine)
           end 
        end 
    else 
        self.ui.m_nodeRecruit100:setVisible(false)
    end    
end

return HeroRecruitCell