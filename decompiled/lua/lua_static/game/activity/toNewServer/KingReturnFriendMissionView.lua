
local KingReturnFriendMissionView = class("KingReturnFriendMissionView", function()
    return cc.Layer:create()
end)

function KingReturnFriendMissionView:create (viewSize)
    local view = KingReturnFriendMissionView.new()
    Drequire("game.activity.toNewServer.KingReturnFriendMissionView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function KingReturnFriendMissionView:ctor ()
	MyPrint('KingReturnFriendMissionView:ctor')
	self.ctl = ToNewServerController.getInstance().friendMissionCtl
    ToNewServerController.getInstance():getFriendMissionData()
    self.FestivalActRecruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local _,newActId = self.FestivalActRecruitmentCtl:isOpen()
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local open, festivalId, actId = festivalCtl:isRecruitActivityOpen()
    self.recruitFestId = festivalId
    self.recruitActId = newActId or actId
    self.m_code = ""
end

function KingReturnFriendMissionView:initView ()
    --dump("KingReturnFriendMissionView:initView+++")
    CCLoadSprite:call("loadDynamicResourceByName", "ArtUseRes")
    local spr = nil
    local icon = CCLoadSprite:call("getSF", "UserDragonReward.png")
    if icon ~= nil then
        spr = CCLoadSprite:call("createSprite", "UserDragonReward.png")
    else
        dump("error:dragon gift bg icon is not found+++")
        spr = CCLoadSprite:call("createSprite", "banner.png")
        -- self.ui.m_pNodePic:setScale(1)
    end
    self:showCallback()
    -- self:initData()
    local label_wid = self.ui.m_dollorLabel:getContentSize().width
     -- 按钮
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_leftBtn, getLang("4249896")) -- 4249896=激活
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rightBtn, getLang("165500")) -- 165500=求助
    self.ui.m_haveGetLabel:setString(getLang("140238"))
    self.ui.m_haveGetNode:setZOrder(6868)
    return true
end

function KingReturnFriendMissionView:showCallback()
    local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId) --“美元”
    self.ui.m_numLabel:setString(getLang("4249621"))
    if tinfo then      
        self.ui.m_dollorLabel:setString("$"..tinfo:call("getCNT"))
    else
        self.ui.m_dollorLabel:setString("$0")
    end
end

function KingReturnFriendMissionView:setPlayerInfo()
    if self.m_info.friendUid then --已绑定
        local pic = self.m_info.friendPic
        if not pic or pic == "0" then
            pic = "g044.png"
        else
            pic = pic .. ".png"
        end
        local picfraId = ""
        if self.m_info.friendPicfraId and self.m_info.friendPicfraId ~= "" then 
            picfraId = self.m_info.friendPicfraId
        end

        local head = CCCommonUtilsForLua:call("makeUserHeadIcon",self.m_info.friendUid, pic, picfraId, self.m_info.friendPicVer, 80)
        self.ui.m_iconSpNode:addChild(head)
        self.ui.m_nameLabel:setString(self.m_info.friendName)

        if tonumber(self.m_info.friendIsOnline) == 0 then
            local dt = getTimeStamp() - tonumber(self.m_info.friendOffLineTime)/1000
            local timeStr = ""
            local timedt = 0
            if dt >= 24 * 60 * 60 then
                timedt = dt / (24 * 60 * 60)
                timeStr = tostring(math.floor(timedt)) .. getLang("105592")
            elseif dt >= 60 * 60 then
                timedt = dt / (60 * 60)
                timeStr = tostring(math.floor(timedt)) .. getLang("105591")
            elseif dt >= 60 then
                timedt = dt/60
                timeStr = tostring(math.floor(timedt)) .. getLang("105590")
            else
                timeStr = "1" .. getLang("105590")
            end
            timeStr = timeStr .. " " .. getLang("105593")
            self.ui.m_timeLabel:setString(timeStr)
            self.ui.m_timeLabel:setColor(cc.c3b(222, 222, 222))
        else
            self.ui.m_timeLabel:setString(getLang("115242"))
            self.ui.m_timeLabel:setColor(cc.c3b(110, 222, 0))
        end
        self.ui.m_tipsLabel:setVisible(false)
        self.ui.m_bindBtn:setVisible(false)
        self.ui.m_contectBtn:setVisible(true)
        self.ui.m_particleNode:removeAllChildren()
    else --未绑定
        self.ui.m_tipsLabel:setVisible(true)
        self.ui.m_bindBtn:setVisible(true)
        self.ui.m_contectBtn:setVisible(false)
        self:addBindParticle()
    end
end

function KingReturnFriendMissionView:addBindParticle()
    local _nodeEffect = self.ui.m_particleNode
    if _nodeEffect then
        _nodeEffect:removeAllChildren()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
        local plistPath = rootPath.."skinparticle/"
        local tblParticle = {
            {"mofashu_mianfei1", 0, 25, 0.7, 1},  --上
            {"mofashu_mianfei1", 0,-25, 0.7, 1},  --下
            {"mofashu_mianfei2",-74, 0, 1, 0.9},  --左
            {"mofashu_mianfei2", 74, 0, 1, 0.9},  --右
        }
        for _,parInfo in pairs(tblParticle) do 
            if parInfo and #parInfo >= 3 then 
                local particle = ParticleController:call("createParticleForLua", plistPath..parInfo[1])
                if particle then
                    _nodeEffect:addChild(particle)
                    particle:setContentSize(99999,99999)
                    particle:setPosition(parInfo[2],parInfo[3])
                    particle:setScaleX(parInfo[4])
                    particle:setScaleY(parInfo[5])
                end
            end
        end
    end
end

function KingReturnFriendMissionView:refreshBind()
    -- 初始化界面
    --已绑定
	if self.m_info.friendUid then
		self.ui.m_codeNode:setVisible(true)
		--self.ui.m_mainTitle:setPositionY(self.ui.m_codeNode:getPositionY())
		self.ui.m_mainTitle:setString(getLang("4250145")) -- 4249898=您与王国{0}的领主{1}绑定为战友，您进行“王者归来”活动时，也将为您的战友提供奖励
        self.ui.m_leftBtn:setVisible(false)
        self.ui.m_rightBtn:setVisible(false)
        self.ui.m_rightLabel:setVisible(true)
        self.ui.m_rightLabel:setString(getLang("105295"))
        if self.m_editBox then self.m_editBox:setVisible(false) end
        self.ui.m_leftLabel:setVisible(true)
        self.ui.m_leftLabel:setString(getLang("4249889"))
        self.ui.m_activeRwdTitle:setString(getLang("4250146"))
        self.ui.m_haveGetNode:setVisible(true)
    else
        self.ui.m_haveGetNode:setVisible(false)
        self.ui.m_activeRwdTitle:setString(getLang("4250146"))
        self.ui.m_mainTitle:setString(getLang("4250145")) -- 4249895=输入其他活跃玩家提供的邀请码，帮助他人获得奖励
        -- 激活码
        self.ui.m_leftLabel:setString(getLang("4249889")) -- 4249889=邀请码
        self.ui.m_rightLabel:setVisible(false)
        -- 输入框
        local editSize = self.ui.m_inputNode:getContentSize()
        local editpic = CCLoadSprite:call("createScale9Sprite", "blankFrame.png")
        editpic:setContentSize(editSize)
        editpic:setInsetBottom(1)
        editpic:setInsetTop(1)
        editpic:setInsetRight(1)
        editpic:setInsetLeft(1)
        self.m_editBox = CCEditBox:create(editSize, editpic) -- 输入框尺寸，背景图片
        self.m_editBox:setPosition(cc.p(editSize.width / 2, editSize.height / 2))
        self.m_editBox:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_editBox:setFontColor(cc.c3b(132, 233, 170))
        self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) -- 输入键盘返回类型，done，send，go等
        self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) -- 输入模型，如整数类型，URL，电话号码等，会检测是否符合
        local invitationCode = GlobalData:call("shared"):getProperty("invitationCode")
        
        if invitationCode == "" then  -- 自动填充url的激活码
            self.m_editBox:setPlaceHolder(getLang("4250106"))
        else
            self.m_code = invitationCode
            self.m_editBox:setText(invitationCode)
        end
        self.m_editBox:setMaxLength(16)
        local function editBoxHandler(strEventName, pSender)
            if tostring(pSender) == "began" then
                -- 光标进入，选中全部内容
            elseif tostring(pSender) == "ended" then
                -- 当编辑框失去焦点并且键盘消失的时候被调用
            elseif tostring(pSender) == "return" then
                -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
                self:editBoxReturn()
            elseif tostring(pSender) == "changed" then
                -- 输入内容改变时调用
            end
        end
        self.m_editBox:registerScriptEditBoxHandler(editBoxHandler)
        self.ui.m_inputNode:removeAllChildren()
        self.ui.m_inputNode:addChild(self.m_editBox)
	end

    local data = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance():getData(self.recruitActId)
    -- dump(data, "recruitActId")
    if not data then return end
    self.activeRewardId = data.returnAwardId
    self:setReward()
end

function KingReturnFriendMissionView:setReward( )
	local reward = GlobalData:call("getCachedRewardData", self.activeRewardId)
    local rewardData = arrayToLuaTable(reward)
    if #rewardData > 0 then
        self.ui:setTableViewDataSource("m_listView", rewardData)
        if self.m_info.friendUid then self.ui.m_listView:setTouchEnabled(false) end
    else
        GlobalData:call("requestRewardData", self.activeRewardId)
    end
end

function KingReturnFriendMissionView:editBoxReturn()
	self.m_code = self.m_editBox:getText()
end

function KingReturnFriendMissionView:onFinished( params )
    local tbl = dictToLuaTable(params)
    GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArray), true)
    local tinfo = ToolController:call("getToolInfoForLua", ToNewServerController.getInstance().itemId)
    if tinfo then
    --     tinfo:call("setCNT",tonumber(tbl.dollarData.count))
        local cnt = tinfo:call("getCNT")
        self:showParticle()
        self.ui.m_dollorLabel:setString("$"..tostring(cnt))
    end
    
    self.ctl.tipsNum = self.ctl.tipsNum - 1
    if self.ctl.tipsNum < 0 then self.ctl.tipsNum = 0 end
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
end

function KingReturnFriendMissionView:showParticle( )
    local sc = cc.ScaleTo:create(0.5,1.4)
    local sc2 = cc.ScaleTo:create(0.1,1)
    local sequence = cc.Sequence:create(sc,sc2)
    self.ui.m_dollorLabel:runAction(sequence)
end

function KingReturnFriendMissionView:refresh(params)
    local tbl = dictToLuaTable(params)
    if tbl.activityId and tbl.activityId == self.recruitActId then
        ToNewServerController.getInstance():getFriendMissionData()
    end
end

function KingReturnFriendMissionView:rewardBack(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end
    if self.activeRewardId and self.activeRewardId == rewardId then
        self:setReward()
    end
end

function KingReturnFriendMissionView:onEnter ()
    registerScriptObserver(self, self.onClickContectBtn, "contect_friend")
    registerScriptObserver(self, self.initData, 'refersh_friend_mission_bonus_data')
    registerScriptObserver(self, self.onFinished, "got_friend_mission_bonus") 
    registerScriptObserver(self, self.refresh, "MSG_FESTIVAL_ACTIVITIES_DATA")
    registerScriptObserver(self, self.rewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnFriendMissionView:onExit ()
    unregisterScriptObserver(self, "contect_friend")
    unregisterScriptObserver(self, 'refersh_friend_mission_bonus_data')
    unregisterScriptObserver(self, "got_friend_mission_bonus")
    unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function KingReturnFriendMissionView:pushUpdateTipCountMsg ()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("KingReturnLevel"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
end

function KingReturnFriendMissionView:initData (params)
    local tbl = dictToLuaTable(params)
    -- dump(tbl, "KingReturnFriendMissionView")
    self.m_info = tbl
    self.m_taskList = tbl.taskInfos
    -- dump(tbl.taskInfos,"KingReturnFriendMissionView:initData~~~~")
    self.m_showData = {}
    self:setMissionList()
    self:setPlayerInfo()
    --self:refreshBind()
end

function KingReturnFriendMissionView:setMissionList ()
    self.m_showData = {}
    local tempTbl1 = {}
    local tempTbl2 = {}
    local tempTbl3 = {}
    local tipsNum = 0
    local rewardArray = {}
    for k, v in pairs(self.m_taskList or {}) do
        if v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) <= tonumber(v.taskProcessNum) then 
            table.insert(tempTbl1, v) --已完成未领取
            tipsNum = tipsNum + 1
        elseif v.taskAlreadyReward == "0" and tonumber(v.taskTargetNum) > tonumber(v.taskProcessNum) then 
            table.insert(tempTbl2, v) --未完成
        else
            table.insert(tempTbl3, v) --已领取
        end
        table.insert(rewardArray, v.rewardId)
    end
    function sortByTaskIndex(a,b)
        return tonumber(a.taskIndex) < tonumber(b.taskIndex)
    end
    table.sort(tempTbl1, sortByTaskIndex)
    table.sort(tempTbl2, sortByTaskIndex)
    table.sort(tempTbl3, sortByTaskIndex)
    for k,v in pairs(tempTbl1) do 
        self.m_showData[#self.m_showData+1] = v
    end
    for k,v in pairs(tempTbl2) do 
        self.m_showData[#self.m_showData+1] = v
    end
    for k,v in pairs(tempTbl3) do 
        self.m_showData[#self.m_showData+1] = v
    end
    -- dump(self.m_showData, "KingReturnFriendMissionView:setMissionList~~~")
    self.ctl.tipsNum = tipsNum
    CCSafeNotificationCenter:postNotification("return_cell_refresh_tip_count")
    self.ui:setTableViewDataSource("m_listTableView", self.m_showData)
    self:pushUpdateTipCountMsg()
    GlobalData:call("requestMultiRewardData", rewardArray)
end

function KingReturnFriendMissionView:onClickUseBtn(  )
    CCSafeNotificationCenter:postNotification("KingReturnView:jumpToIndexView", CCString:create("discount"))
end

function KingReturnFriendMissionView:onClickContectBtn(  )
    if self.m_info and self.m_info.friendUid then
        MailController:call("getInstance"):call("openMailDialogViewFirst", self.m_info.friendName, self.m_info.friendUid)
    else
        YesNoDialog:show(getLang("4250108"))
    end
end

function KingReturnFriendMissionView:onClickBindBtn(  )
  
    if self.FestivalActRecruitmentCtl:showPopView() then
        CCSafeNotificationCenter:postNotification("close_KingReturnView")
        return
    end
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local open, festivalId, actId = festivalCtl:isRecruitActivityOpen()
    if open then  
        CCSafeNotificationCenter:postNotification("close_KingReturnView")
        require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(festivalId, actId)
    end
end

function KingReturnFriendMissionView:onClickLeftBtn()
    -- 激活（绑定）
    if string.len(self.m_code) ~= 16 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249897")) -- 4249897=输入的激活码无效请重新输入
        return
    end
    local isNewOpen ,newActId =  self.FestivalActRecruitmentCtl:isOpen()
    local recruitmentCtl = require("game.FestivalActivities.FestivalActivitiesRecruitmentController").getInstance()
    local festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    local open, festivalId, actId = festivalCtl:isRecruitActivityOpen()
    
    if isNewOpen or open then recruitmentCtl:reqBind(newActId or actId, self.m_code) end
end

function KingReturnFriendMissionView:onClickRightBtn()
    ChatController:call("sendCountryChat", getLang('4249899'), 0, 0) -- 4249899=我是刚回归的老玩家，有朋友能给我一个邀请码吗？
    ChatController:call("openChatViewUI")
end

return KingReturnFriendMissionView

