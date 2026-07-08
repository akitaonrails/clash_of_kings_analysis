
local SBFLeaderElectionView = class("SBFLeaderElectionView", function ( )
    return PopupBaseView:create()
end)
-- @Description: 天空战场 选举页面选择cell
local SBFLeaderCell = class("SBFLeaderCell", function()
    return cc.Layer:create()
end)

function SBFLeaderCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFLeaderElectionCell.ccbi",0,nil,true,{
        'onVoteClick'
    })
    self.m_ctrl = SBFCampCtrl.getInstance()
   -- self.ui.m_dispatchBtn:setSwallowsTouches(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_vote, getLang("52661062"))
end

function SBFLeaderCell:refreshCell(data , idx)
    self.m_data = data
    local info = data.uinfo
    self.m_info = info
    self.ui.m_name:setString(info.name)
    self.ui.m_power:setString(CC_CMDITOA(data.power))
    self.ui.m_onLine:setString(getLang("137793",data.vote))
    self.ui.m_headIcon:removeAllChildren()
    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
    -- 判断是否是自己投过票的玩家
    local findItem,idx = table.find(self.m_ctrl.m_electToUser, function(cur)
        return tonumber(cur) == tonumber(info.uid)
    end)
    self.ui.m_vote:setVisible(true)
    self.ui.m_tips:setString("")
    if findItem then
        self.ui.m_vote:setVisible(false)
        self.ui.m_tips:setString(getLang("52661063"))
    end
end
-- 投票
function SBFLeaderCell:onVoteClick()
    if tonumber(SBFCampCtrl.getInstance().m_curHaveVote) <= 0 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661156"))
        return
    end

    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    local function callfunc()
        self.m_ctrl:reqVote(self.m_data.uinfo.uid)
    end  
    local view = YesNoDialog3.create("", getLang("52661148"), callfunc, {oneBtnOK = false})      	
    PopupViewController:addPopupView(view)

end

function SBFLeaderElectionView:create()
	local view = SBFLeaderElectionView.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFLeaderElectionView_ui"):create(view, 0)
    if view:initView() then
       return view
    end
end
-- initView -- 初始化视图
function SBFLeaderElectionView:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
    self.m_data = {}
    -- 请求任务数据
    SBFCampCtrl.getInstance():reqTask()

    self:initTableView()
    self:showView()
    --self:refreshView()
  
    return true
end

function SBFLeaderElectionView:onEnter()
    self.ui.m_titleTxt:setString(getLang("52661056"))
    self:setTitleName(getLang("52661056"))
    UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshView, "LEADER_VOTE_CALLBACK")
    registerScriptObserver(self, self.showTaskRed, "UPDATE_TASK_RED")
   
    registerScriptObserver(self, self.refSearchView, "LEADER_SEARCH_CALLBACK")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function SBFLeaderElectionView:onExit()
	unregisterScriptObserver(self, "LEADER_VOTE_CALLBACK")
    unregisterScriptObserver(self, "UPDATE_TASK_RED")
    unregisterScriptObserver(self, "LEADER_SEARCH_CALLBACK")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    --gNotifierCenter:ignoreScope(self)
end

function SBFLeaderElectionView:showView()
	self.m_tableView:reloadData()
   -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_taskBtn,"任务")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankBtn, "排行")
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBtn, "搜索")
    local curStage = self.m_campCtrl:getDetailById(self.m_campCtrl.m_subFSM)
    if curStage == nil then
        return
    end
    self.ui.m_rankDes:setString(getLang("52661058"))
     -- 计算倒计时
     self.m_time = self.m_campCtrl:getStageEndTime(curStage.stage)
     self.hasInit = true
     --self.ui.m_stageName:setString(getLang(curStage.name))
     self.ui.m_timeLeft:setPositionX(self.ui.m_stageName:getPositionX() + self.ui.m_stageName:getContentSize().width + 5)
     self:update()
     self:initInputBox()
end
-- 任务红点
function SBFLeaderElectionView:showTaskRed()
    self.ui.m_red:setVisible(false)
    for key, v in pairs(self.m_campCtrl.m_taskArr) do
        if atoi(v.process) >= atoi(v.targetNum) and v.isReward == "0" then
            self.ui.m_red:setVisible(true)
        end
    end 
    self:refreshView()
end
-- 倒计时
function SBFLeaderElectionView:update(dt)
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()    
    if curTime > self.m_time then
        -- 本轮结束
        self.hasInit = false
        return
    elseif curTime < self.m_time then
        -- 剩余时间
        self.ui.m_timeLeft:setString(getLang("52661027",format_time(self.m_time - curTime)))
    end
end

function SBFLeaderElectionView:refSearchView()
    self.m_data = {}
    for key, v in pairs(self.m_campCtrl.m_searchArray) do
        table.insert(self.m_data,v)
    end
    self.m_tableView:reloadData()
end

function SBFLeaderElectionView:refreshView()
    self.m_data = {}
    self.ui.m_rankDes:setString(getLang("52661058",self.m_campCtrl.m_electNum))
    self.ui.m_numVote:setString(self.m_campCtrl.m_curHaveVote)
    self.ui.m_voteDes:setString(getLang("52661059"))
    local index = 0
    for key, v in pairs(self.m_campCtrl.m_leaderRank) do
        index = index + 1
       
        table.insert(self.m_data,v)
    end
    table.sort(self.m_data, function(d1, d2)
        return tonumber(d1.power) > tonumber(d2.power)      
    end)
    self.m_tableView:reloadData()
end

function SBFLeaderElectionView:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView( tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width,self.ui.m_listNode:getPositionY()))
    local size =self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
    self.m_cellTbl = {}
end
-- 初始化输入框
function SBFLeaderElectionView:initInputBox()
    self.ui.m_inputBase:removeAllChildren()
    local _inputSize = self.ui.m_inputBase:getContentSize()
	local _inputPic = CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png")
    _inputPic:setContentSize(_inputSize)
    _inputPic:setInsetBottom(1)
    _inputPic:setInsetTop(1)
    _inputPic:setInsetRight(1)
    _inputPic:setInsetLeft(1)
    _inputPic:setVisible(false)
    _inputPic:setAnchorPoint(cc.p(0,0.5))

    local inputBox = CCEditBox:create(_inputSize,_inputPic)
    inputBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    inputBox:setMaxLength(30)
    inputBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    inputBox:setPosition(ccp(15, _inputSize.height/2))
    inputBox:setFontSize(12)
    inputBox:setFontColor(cc.c3b(236, 220, 170))
    inputBox:setAnchorPoint(cc.p(0,0.5))
    inputBox:setPlaceHolder(getLang("9442071"))   
    --inputBox:setText(getLang('9442071'))
	self.ui.m_inputBase:addChild(inputBox)
    self.m_inputBox = inputBox

    local function editCB (strEventName,pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            -- print("self.m_editOpen = true")
            self.m_editOpen = true
        elseif tostring(pSender) == "ended" then
            -- 当编辑框失去焦点并且键盘消失的时候被
            --self:editBoxReturn() 
        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()     
           
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            --self:editBoxReturn() 
           -- self:editBoxTextChanged(self.m_editBox:getText())   
              
        end
    end
    self.m_inputBox:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等

end

function SBFLeaderElectionView:editBoxReturn()
    local value = self.m_inputBox:getText()
    if value == "" then
        self:refreshView()
       -- self.m_inputBox:setText(getLang('9442071'))
    end
end

function SBFLeaderElectionView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    local  cell = SBFLeaderCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.m_data[luaIdx],luaIdx)
        self.m_cellTbl[idx] = cell
    end
	return cell
end

function SBFLeaderElectionView:numberOfCellsInTableView()
    return math.ceil(#self.m_data / 4)
end

function SBFLeaderElectionView:numberOfGridsInCell()
    return 4
end

function SBFLeaderElectionView:gridSizeForTable()
    return 154, 270
end
-- 查看
function SBFLeaderElectionView:onTaskClick()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFTaskView"):create()
    PopupViewController:addPopupView(view)
end
-- 查询
function SBFLeaderElectionView:onSearchClick()
    local nameTxt = self.m_inputBox:getText()
    if nameTxt == getLang('9442071') or nameTxt == "" then
        return
    end
    self.m_campCtrl:reqPresentSearch(nameTxt)
end
-- 排行榜
function SBFLeaderElectionView:onRankClick()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFLeaderRank"):create()
    PopupViewController:addPopupInView(view)
end

function SBFLeaderElectionView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFLeaderElectionView:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661404"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end
return SBFLeaderElectionView
