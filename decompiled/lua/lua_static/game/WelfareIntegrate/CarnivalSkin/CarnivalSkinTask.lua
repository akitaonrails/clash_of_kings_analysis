-- @Author:fenghaibin 
-- @Date: 2021-09-09
-- @Description: 狂欢皮肤解锁 任务页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local CarnivalSkinTask = class("CarnivalSkinTask", function() 
    return cc.Layer:create() 
end)

function CarnivalSkinTask:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"CarnivalSkinTask.ccbi",0,params.viewSize,true,
    {'onClickBackMain','onClickBtnFaq','onClickGet','onClickCancel'})
	self:initView(params) 
end

function CarnivalSkinTask:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.CarnivalSkin.CarnivalSkinMgr").getInstance()
    end
    return self.m_mgrIns
end

function CarnivalSkinTask:initView(data)
    self.m_parentIns = data.parentIns
    self:initStaticTxt()
    self:initTableView()
    self:updateTimer()
    self:getMgrIns():getEvent('refreshTaskView'):add(self.refreshView,self)
    self:refreshView(data)
end

function CarnivalSkinTask:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt, getLang('52246943') },
        {self.ui.m_notSelectTxt, getLang('52246947') },
        {self.ui.m_usePowerTxt, getLang('52246948') },
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
		{self.ui.m_btnCancel,"52246949"}, --9900226=放弃
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], getLang(v[2]))
	end
end

function CarnivalSkinTask:refreshView(data)
    local skinRefresh = false
    if not table.isNilOrEmpty(data) then
        if data.getSkinBack then
            self.m_skinRwd.isGot = 1
            self.m_skinRwd.isSelect = 0
        else
            self.m_skinRwd = data.skinRwd
            skinRefresh = true
        end
    end
    local skinRwd = self.m_skinRwd
    self.m_inGotMode = skinRwd.isGot == 1
    self.m_inSelectMode = false
    self.ui.m_notSelectTxt:setVisible(false)
    self.ui.m_btnGetSkin:setVisible(true)
    if not self.m_inGotMode then
        local rwdSkin = self:getMgrIns():getInSelectReward()
        if not table.isNilOrEmpty(rwdSkin) then
            self.m_inSelectMode = rwdSkin.rewardId == skinRwd.rewardId
            self.ui.m_notSelectTxt:setVisible(rwdSkin.rewardId ~= skinRwd.rewardId)
            self.ui.m_btnGetSkin:setVisible(self.m_inSelectMode)
        end
    end
    self.ui.m_powerNode:setVisible(self.m_inSelectMode)
    self.ui.m_btnGetSkin:setEnabled(not self.m_inGotMode)

    local notUsedPower = atoi(self:getMgrIns():getCurDataMem('notUsedPower'))
    self.ui.m_notUsePower:setString('x' .. tostring(notUsedPower))
    self.m_notUsedPower = notUsedPower

    local taskArray = self:getMgrIns():getCurDataMem('taskArray')
    local tableData = clone(taskArray)
    for k, v in pairs(tableData) do
        v.inSelectMode = self.m_inSelectMode
    end
    local offset = self.ui.m_contentTable:getContentOffset()
    self:setTableViewDataSource("m_contentTable", tableData)
    if not self.m_hadInit then
        self.m_hadInit = true
        self.ui.m_oncePower:setString('x'..self:getMgrIns():getCurDataMem('power'))
    else
        self.ui.m_contentTable:setContentOffset(offset)
    end
    if skinRefresh then
        self:refreshSkin(skinRwd)
    end
    self:updateSliderBar(skinRwd)
end

function CarnivalSkinTask:updateSliderBar(skinRwd)
    local usedPower = self.m_inSelectMode and atoi(self:getMgrIns():getCurDataMem('usedPower')) or 0
    local maxPower = skinRwd.totalPower
    usedPower = self.m_inGotMode and maxPower or usedPower
    local labelStr = table.concat({usedPower,'/', maxPower}) 
    self.ui.m_pointTxt:setString(labelStr)
    local scale_x = usedPower >= maxPower and 1 or usedPower / maxPower
    self.ui.m_barSpr:setScaleX(scale_x)

    self.ui.m_oncePowerNode:setVisible(false)
    self.ui.m_btnCancel:setVisible(self.m_inSelectMode and usedPower ~= maxPower)
    local btnStrId = '52246945'   -- 52246945=领取皮肤任务
    if self.m_inGotMode then
        btnStrId = '4249121' -- 4249121=已领取
    elseif self.m_inSelectMode then
        -- 52246948=投入能量  -- 52246951=领取皮肤
        btnStrId = usedPower ~= maxPower and '' or '52246951'
        self.ui.m_oncePowerNode:setVisible(usedPower ~= maxPower)
    end
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetSkin, getLang(btnStrId))
    self.m_maxPower = maxPower
end

function CarnivalSkinTask:refreshSkin(skinRwd)
    self.ui.m_skinNode:removeAllChildren()
    self.ui.m_skinMarchNode:removeAllChildren()
    local rwd_data = self:getMgrIns():getRewards(skinRwd.rewardId)
    local itemId = rwd_data.data[1].value.id
    local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
	if not toolInfo then
        return
    end
	local itemName = toolInfo:call("getName")
    self.ui.m_skinName:setString(itemName)
    self.m_itemName = itemName
    local statusId = luaXmlController:getPropByIdGroup("goods", itemId, "para1")
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", atoi(statusId))
    if ainfo then 
        local avatarType = ainfo:call("getAvatarType")
        local skinName = (avatarType == AvatarType_Castle or avatarType == AvatarType_Aura) 
        and ainfo:call("getOutCastleConfigName") or ainfo:call("getName")

        local pos = ccp(0, 0)
        local tbls = avatarType == AvatarType_March and {skinName,"400","150","1.0","520","0","6"} or nil
        if avatarType == AvatarType_HeadFrame then
            local tbl_frame = AvatarController:getInstance():findHeadFrameInfoByItemId(itemId)
            skinName = tbl_frame and tbl_frame.pic_name or ''
            pos = ccp(165, 100)
        elseif avatarType == AvatarType_Nameplate then
            local tmpPos = self:getOffsetPos(skinName)
            pos = ccp(120 + tmpPos.x, 150 + tmpPos.y)
        elseif avatarType == AvatarType_March then
            pos = ccp(atoi(tbls[2]), atoi(tbls[3]))
        else
            pos = self:getOffsetPos(skinName)
        end
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName,tbls)
        avatarShow:setItemId(itemId)
        local xmlPos = self:getXmlOffsetPos(skinRwd.rewardId)
        local avatarPos = ccp(pos.x + xmlPos.x, pos.y + xmlPos.y)
        avatarShow:setPosition(avatarPos)
        if avatarType == AvatarType_March then
            self.ui.m_skinMarchNode:addChild(avatarShow)
        else
            self.ui.m_skinNode:addChild(avatarShow)
        end
    end
end

function CarnivalSkinTask:getXmlOffsetPos(rewardId)
    local para1Xml = luaXmlController:getPropByIdGroup("activity_panel", self:getMgrIns():getActId(), "para1")
    local posTbl = string.splitNSep(para1Xml, '|;')
    local info = table.find(posTbl, function(cur)
        return cur[1] == rewardId
    end)
    return table.isNilOrEmpty(info) and ccp(0,0) or ccp(atoi(info[2]), atoi(info[3]))
end

function CarnivalSkinTask:getOffsetPos(skinName)
    local pos_x = 0
    local pos_y = 0
    local config = AvatarController:getInstance():getAvatarConfigData(skinName)
    local skeletoncnt = config and tonumber(config["skeletoncnt"]) or 0
    if skeletoncnt > 0 then
        local info = config["skeleton1"]
        local tbl = string.split(info, ",")
        if #tbl > 3 then
            pos_x = atoi(tbl[4])
            pos_y = atoi(tbl[5])
        end
    elseif config and config.posx and config.posy then
        return ccp(atoi(config.posx), 50 + atoi(config.posy))
    end
    return ccp(pos_x, pos_y)
end

function CarnivalSkinTask:onCleanup()
    self:getMgrIns():getEvent('refreshTaskView'):remove(self.refreshView,self)
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
end

function CarnivalSkinTask:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.CarnivalSkin.CarnivalSkinTaskCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "CarnivalSkinTaskCell")
end

function CarnivalSkinTask:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function CarnivalSkinTask:updateTimer()
    if self.timerId then
        XEvtTimer:cancelTimer(self.timerId)
        self.timerId = nil
    end
    -- 140485=活动倒计时:
    self.timerId = XEvtTimer:createCounterTimer(self:getMgrIns():getActivityEndAt(), function(last)
        local strTmp = getLang("140485") or ""
        if last < 0 then
            if self.timerId then
                XEvtTimer:cancelTimer(self.timerId)
                self.timerId = nil
            end
            self.ui.m_timeActTxt:setString(strTmp)
        else
            self.ui.m_timeActTxt:setString(strTmp .. format_time(last))
        end
    end)
end

function CarnivalSkinTask:onClickBackMain()
    if self.m_parentIns then
        self.m_parentIns:clickBackMain()
    end
end

function CarnivalSkinTask:onClickBtnFaq()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("52246942")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function CarnivalSkinTask:onClickGet(pSender)
	if utils.delayClickBtn( pSender, 0.5 ) then
		return
	end
    if not self.m_inSelectMode then
        local function callback( )
            local rewardId = self.m_skinRwd.rewardId
            self:getMgrIns():reqSelectSkin(rewardId)
        end 
        local desTxt = getLang("52246946", self.m_itemName)
        YesNoDialog2(getLang("107527"), desTxt, callback)
        return
    end
    local usedPower = atoi(self:getMgrIns():getCurDataMem('usedPower'))
    local oncePower = atoi(self:getMgrIns():getCurDataMem('power'))
    if self.m_maxPower > usedPower then
        if self.m_notUsedPower < oncePower then
            LuaController:flyHint("", "", getLang("500099")) 
            return
        end
        self:getMgrIns():reqUsePower()
    else
        self:getMgrIns():reqGetSkin()
    end
end

function CarnivalSkinTask:onClickCancel(pSender)
	if utils.delayClickBtn( pSender, 1 ) then
		return
	end
    local curTime = getTimeStamp()
    local cancelTime = atoi(self:getMgrIns():getCurDataMem('cancelSkinTime')) / 1000
    if cancelTime > curTime then
        local e_mStr = os.date("!%d", cancelTime - curTime)
        e_mStr = string.gsub(e_mStr, "^0*(.-)$", "%1")
        LuaController:flyHint("", "", getLang("52246953", e_mStr))
        return
    end
    local function callback( )
        self:getMgrIns():reqCancelSkin()
    end 
    YesNoDialog2(getLang("107527"), getLang("52246950"), callback)
end

return CarnivalSkinTask