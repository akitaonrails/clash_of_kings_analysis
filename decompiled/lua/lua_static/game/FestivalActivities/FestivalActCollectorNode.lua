---收藏家界面
local FestivalActCollectorNode = class("FestivalActCollectorNode", cc.Layer)
function FestivalActCollectorNode:ctor(actId, ccb_ui, view_size)
    CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face")
    CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face1")
    CCLoadSprite:call("loadDynamicResourceByName", "kings_biography_face2")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
    CCLoadSprite:call("loadDynamicResourceByName", "FestivalCollector_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.FestivalActCollectorNode_ui"
	Drequire(ccb_ui):create(self, 0, view_size)
    self.controller = require("game.FestivalActivities.FestivalActCollectorCtr").getInstance()
    self.kingBiographyCtl = require("game.activity.KingBiography.KingBiographyController"):getInstance()
	self.actId = actId 
end

function FestivalActCollectorNode:create(actId, ccb_ui, view_size)
	local node = FestivalActCollectorNode.new(actId, ccb_ui, view_size)
	if node:initNode() then return node end

end

function FestivalActCollectorNode:initNode( )
    self.libaoId= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    self.titleDalog= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")

    self.controller:reqData(self.actId)
    
	return true
end

function FestivalActCollectorNode:refreshUI()
   local actData = self.controller:getData(self.actId)
   if not actData then return end

   local cards =  actData.cards
   if not cards then return end
   if not self:isKingBiographyDataExit() then
       return
   end
    for i = 1, 4 do
        self.ui["m_bookNode"..i]:setVisible(cards[i] ~= nil)
        if cards[i] then
          local detail = self.kingBiographyCtl:getCardDetail(cards[i].cardType, cards[i].cardIndex)
          if detail then
             self:createCard(detail,cards[i],i)
          end
        end
    end
    local text = self:getIsCanReward() and getLang("101313") or getLang("102292")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward,text)
    local isEnabled = not (self:getIsCanReward() and actData.isReward)
    self.ui.m_btnReward:setEnabled(isEnabled)
    self.ui.m_lbLevel:setString(getLang(self.titleDalog,actData.level))
    self.ui.m_nodeSuccess:setVisible(self:getIsCanReward())
    self:getRewardBack()
end

function FestivalActCollectorNode:createCard(detail,card,index)
    local pic = detail.xml and detail.xml.pic or "Icon_biography_card_10kings"
    self.ui["m_bookBgSp" .. index]:setSpriteFrame(CCLoadSprite:call("loadResource", pic .. ".png"))
    
    local lv = detail.data and detail.data.config and tonumber(detail.data.config.level) or 0
    self.ui["m_lbNum" .. index]:setString(lv.."/"..card.limit)
    self.ui["m_lbNum" .. index]:setColor(lv >= card.limit and  cc.c3b(0x1f,0xb8,0x51) or cc.c3b(0xfb,0x12,0x00))

    local str = detail.xml and detail.xml.card_name or ""
    if str ~= "" then
        str = getLang(str)
    end
    --头像
    if detail.data.card_info and detail.data.card_info.u_info then
        local u_info = detail.data.card_info.u_info
        self.ui["m_headNode" .. index]:removeAllChildren()
        local pic = u_info.pic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local head = CCLoadSprite:call("createSprite", pic)
    
        CCCommonUtilsForLua:call("setSpriteMaxSize", head, 40, true)
        self.ui["m_headNode" .. index]:addChild(head)
        local picVer = tonumber(u_info.picVer or 0)
        local uid = u_info.uid
        local m_headImgNode = HFHeadImgNode:call("create")
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            m_headImgNode:call(
                "initHeadImgUrl2",
                self.ui["m_headNode" .. index],
                CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
                1.0,
                35,
                true
            )
        end
        str = u_info.name
        if u_info.abbr and u_info.abbr ~= "" then
            str = "(" .. u_info.abbr .. ") " .. str
        end
    end
    
    self.ui["m_lbName" .. index]:setString(str)

end

function FestivalActCollectorNode:paySuccess(ref)
    local id = ref and ref:getCString()
    if not id  then return end
    if id == self.libaoId then
       self.controller:reqData(self.actId)
    end
        
end

function  FestivalActCollectorNode:getRewardBack(ref)
    local actData = self.controller:getData(self.actId)
    if not actData then return end
    if ref and ref:getCString() ~= actData.rewardId then
        return
    end
   
    local rwd = GlobalData:call("getCachedRewardData", actData.rewardId)
    if rwd then
        local data = arrayToLuaTable(rwd) 
        self.ui:setTableViewDataSource("m_listTableView", data)
    else
        GlobalData:call("shared"):call("requestRewardData", actData.rewardId)
    end
end

function FestivalActCollectorNode:onClickReward()
    if self:getIsCanReward() then
        local actData = self.controller:getData(self.actId)
        if not actData then return end
        self.ui.m_btnReward:setEnabled(false)
        self.controller:reqReward(actData.level)
    elseif string.isNilOrEmpty(self.libaoId) then
        local actData = self.controller:getData(self.actId)
        if not actData or not actData.cards then 
            return 
        end
        local card = actData.cards[1]
        local view = Drequire("game.activity.KingBiography.KingBiographyBookView"):create(card.cardType)
        if view then
            PopupViewController:call("addPopupInView", view)
        end
    else
        CCCommonUtilsForLua.jumpToTarget(115,tonumber(self.libaoId == "" and 1 or self.libaoId))
    end
end

function FestivalActCollectorNode:onClickCard(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 4 then return end
    --跳转卡牌升级
    local actData = self.controller:getData(self.actId)
    local card = actData.cards[tag]
    local bookType, cardIndex = tonumber(card.cardType),tonumber(card.cardIndex)
    local view = Drequire("game.activity.KingBiography.KingBiographyUpgradeCardView"):create(bookType, cardIndex)
    PopupViewController:call("addPopupView", view)
end

function FestivalActCollectorNode:isKingBiographyDataExit()
    return  self.kingBiographyCtl.bookDataList and #self.kingBiographyCtl.bookDataList >= 0
end

function FestivalActCollectorNode:getIsCanReward()
    local data = self.controller:getData(self.actId)
    if not data then return false end
   
    if data and data.cards then
        for i, v in ipairs(data.cards) do
            local detail = self.kingBiographyCtl:getCardDetail(v.cardType,v.cardIndex)
            local lv = detail and detail.data and detail.data.config and tonumber(detail.data.config.level) or 0
           
            if lv < v.limit then
                return false
            end
        end
    end
    return true
end

function FestivalActCollectorNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "KingBiography:upgradeCard") 
    registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA") 
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK") 
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    if self.controller:getActEntrance() == '1' then
		self:updateTimer()
	end
end

function FestivalActCollectorNode:onExit( )
    unregisterScriptObserver(self, "KingBiography:upgradeCard")
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function FestivalActCollectorNode:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self.controller:getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(getLang("52097713"))
            self.ui.m_timeSpr:setPositionX(-50)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
            self.ui.m_timeSpr:setPositionX(60 - self.ui.m_timeActTxt:getContentSize().width)
        end
    end)
end

return FestivalActCollectorNode