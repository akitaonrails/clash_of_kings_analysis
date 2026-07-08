--[[ 
    通用邮件
    @author: Awen
    @date: 2020-06-15
 ]]
local MailBattleBossReportView = class("MailBattleBossReportView", function() return PopupBaseView:create() end)
local json = require("CommonLib.dkjson")

MailBattleBossReportRankCell = class("MailBattleBossReportRankCell", cc.Layer)

function MailBattleBossReportRankCell:ctor()
    Drequire("game.Mail.MailBattleBossReportRankCell_ui"):create(self, 1)
    --self:createTableView()
end

-- function MailBattleBossReportRankCell:initView()
-- 	local touchLayer = cc.Layer:create()
-- 	self:addChild(touchLayer)
-- 	--self.aaCtrl = require("game.AllianceActive.AllianceActiveController").getInstance()
	
-- 	return true
-- end

function MailBattleBossReportRankCell:onEnter( )

end

function MailBattleBossReportRankCell:onExit( )
	
end

function MailBattleBossReportRankCell:refreshCell(info, idx)
	-- dump(info, "MailBattleBossReportRankCell:refreshCell", 10)
	self.m_info = info
	local rankNum = idx
	local ret = CCLoadSprite:call("getSF", "hanshuang_icon_paiming"..(rankNum)..".png")
	if ret then
		self.ui.m_sprRank:setVisible(true)
		self.ui.m_rankLabel:setVisible(false)
		self.ui.m_sprRank:setSpriteFrame(ret)
	else
		self.ui.m_sprRank:setVisible(false)
		self.ui.m_rankLabel:setVisible(true)
		self.ui.m_rankLabel:setString(tostring(rankNum))
	end

	self.ui.m_headNode:removeAllChildren()
	local head = self.m_info.pic or "g044"
	head = head .. ".png"
	local uid = self.m_info.uid
	local picVer = self.m_info.picVer
	local picfraId = self.m_info.picfraId
	self.ui.m_headNode:removeAllChildren()
	local picSpr = CCCommonUtilsForLua:call("makeUserHeadIcon", uid, head, picfraId, picVer, 70)
	self.ui.m_headNode:addChild(picSpr)

	self.ui.m_name:setString(self.m_info.name or "")
    self.ui.m_damagPpoints:setString(getLang("52793254"))
	self.ui.m_damageValue:setPositionX(self.ui.m_damagPpoints:getPositionX() + self.ui.m_damagPpoints:getContentSize().width+5)
	self.ui.m_damageValue:setString((CC_CMDITOA(self.m_info.killCount) or "0"))

end


function MailBattleBossReportView.create(mailInfo)
    local view = MailBattleBossReportView.new()
    Drequire("game.Mail.MailBattleBossReportView_ui"):create(view, 5)
    if view:initView(mailInfo) == false then
        return nil
    end
    return view
end

function MailBattleBossReportView:initView(mailInfo)
    -- Dprint("MailBattleBossReportView:initView")
    if mailInfo == nil then
        return false
    end
    self.mailInfo = mailInfo
    self.isGetReward = false

    registerTouchHandler(self)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true)

    local mailType = self.mailInfo:getProperty("type")
    local mailTitle = self.mailInfo:getProperty("title")
    local mailFromName = self.mailInfo:getProperty("fromName")
    local mailUid = self.mailInfo:getProperty("uid")
    local content = mailInfo:getProperty("showContent")
    local jsonObj = json.decode(content)
    if jsonObj == nil then
        return false
    end

    self.pointId = jsonObj.xy
  
    local boss = require("game.allianceBossNew.NewAllianceBossController").getInstance():getBossConfigById(jsonObj.bossId)
    local point = WorldController:call("getPointByIndex", tonumber(jsonObj.xy))
    self.ui.m_labelTitle2:setString(getLang("105518",point.x,point.y))
    self.ui.m_damagPpoints:setString(getLang("52793291",getLang(boss.boss_name),CC_CMDITOA(jsonObj.totalKillCount)))

    local rankList = self.mailInfo:getProperty('rankList')
    self.m_rankData = {}
    for _,v in ipairs(jsonObj.rankList or {}) do
    
        table.insert(self.m_rankData, v)
    end

    table.sort(self.m_rankData, function(a,b)
        return atoi(a.killCount) > atoi(b.killCount)
    end)

    -- 标题2
    self.ui.m_labelTitle:setString(getLang("52793322"))
    -- 日期
    local stamp = self.mailInfo:getProperty("createTime")
    self.ui.m_labelDate:setString(CCCommonUtilsForLua:call("timeStampToDate", stamp/1000))

    local heightTitle2 = self.ui.m_labelTitle2:getContentSize().height
    local heightDate = self.ui.m_labelDate:getContentSize().height
    local viewSize = self.ui.m_nodeList:getContentSize()
    -- if heightTitle2 > heightDate then
    --     self.ui.m_nodeContent:setPositionY(self.ui.m_nodeContent:getPositionY() - heightTitle2 + heightDate)
    --     viewSize.height = viewSize.height - heightTitle2 + heightDate
    --     self.ui.m_nodeList:setContentSize(viewSize)
    -- end

    -- 


    if self.mailInfo:getProperty("isReadContent") then
        self:refreshView()
    else
        MailController:call("readMailFromServer", mailUid, tostring(mailType))
        GameController:call("getInstance"):call("showWaitInterface")
    end

   
    self.ui.m_nodeArrow:setVisible(false)
    if isFunOpenByKey("mail_optimize") then
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.ui.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.ui.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.ui.m_arrowRight:setVisible(false)
                end
            end
        end
    end
    return true
end

function MailBattleBossReportView:refreshView()
    self.ui.m_nodeList:removeAllChildren()
    local viewSize = self.ui.m_nodeList:getContentSize()

    self:createTableView()

    -- self.totalHeight = self.totalHeight + 100
    -- self.nodeList:setPositionY(self.totalHeight)
    -- self.m_scrollView:setContentSize(cc.size(viewSize.width, self.totalHeight))
    -- self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - self.totalHeight))
end

function MailBattleBossReportView:createTableView()
    self.ui.m_nodeList:removeAllChildren()
    local tableView = cc.TableView:create(self.ui.m_nodeList:getContentSize())
    self.ui.m_nodeList:addChild(tableView)
    tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    tableView:setDelegate()
    tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    tableView:registerScriptHandler(function(tab, idx) return self:cellsInRewardsTableView(tab, idx) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    tableView:reloadData()
    self.rewardsTableView = tableView
end

function MailBattleBossReportView:cellSizeForTable(tab, idx)
    return 534,125
end

function MailBattleBossReportView:cellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = MailBattleBossReportRankCell.new()
    end

    cell:refreshCell(self.m_rankData[idx],idx)
  
    return cell
end

function MailBattleBossReportView:cellsInRewardsTableView(tab, idx)
    local count =  #self.m_rankData 
    return count
end


function MailBattleBossReportView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    registerScriptObserver(self, self.refreshView, "mailGetRewardRefresh")
end

function MailBattleBossReportView:onExit()
    unregisterScriptObserver(self, "mailContentRead")
    unregisterScriptObserver(self, "mailGetRewardRefresh")
end

-- 点击跳转
function MailBattleBossReportView:onClickBtnGoto(param)
    local point = WorldController:call("getPointByIndex", tonumber(self.pointId))
	if SceneController:call("getCurrentSceneId") == 11 then
		WorldMapView:call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", 11, false, true, tonumber(self.pointId))
	end
	PopupViewController:call("forceClearAll", true)
end


-- 点击删除邮件
function MailBattleBossReportView:onClickBtnDelete()
    if PopupViewController:call("getPlayingInAnim") then
        return
    end

    if self.mailInfo:getProperty("rewardStatus") == 0 and string.isNilOrEmpty(self.mailInfo:getProperty("rewardId")) == false then
        LuaController:flyHint("", "", getLang("105512"))    --105512=请领取奖励后再删除邮件！
        return
    end
    if self.mailInfo:getProperty("save") ~= 0 then
        LuaController:flyHint("", "", getLang("105575"))    --105575=邮件已锁定。
        return
    end

    -- 105570=您真的要删除该邮件吗？
    YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() 
        MailController:call("getInstance"):call("removeMail", self.mailInfo:getProperty("uid"), tostring(self.mailInfo:getProperty("type")))
        PopupViewController:call("goBackPopupView")
    end ), false)
end



function MailBattleBossReportView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function MailBattleBossReportView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function MailBattleBossReportView:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

return MailBattleBossReportView
