
local SBFOfficalAppointment = class("SBFOfficalAppointment", function ( )
    return PopupBaseView:create()
end)

local SBFOfficalAppointmentCell = class("SBFOfficalAppointmentCell", function()
    return cc.Layer:create()
end)

function SBFOfficalAppointmentCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"SBFOfficalAppointmentCell.ccbi",0,nil,true,{
        'onAppointmentClick','onCancleClick'
    })
    self.m_officalUid = 0
    self.m_ctrl =  SBFCampCtrl.getInstance()
    --self.ui.m_dispatchBtn:setSwallowsTouches(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointmentBtn, getLang("52661066"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancleBtn, getLang("52661067"))
end

function SBFOfficalAppointmentCell:onEnter()
  
	registerScriptObserver(self, self.onSuccessOfficer, "skyFightHandler.appointOfficer")
end

function SBFOfficalAppointmentCell:onExit()
	unregisterScriptObserver(self, "skyFightHandler.appointOfficer")
end

function SBFOfficalAppointmentCell:onSuccessOfficer(ref)
    local tbl = dictToLuaTable(ref)
    if self.m_officalUid == 0 then
        return
    end
    self.m_officalUid = 0
    if tbl.infoDic.cancel == true then
        self.ui.m_appointmentBtn:setVisible(true)
        self.ui.m_cancleBtn:setVisible(false)
    else
        self.ui.m_appointmentBtn:setVisible(false)
        self.ui.m_cancleBtn:setVisible(true)
    end
end

function SBFOfficalAppointmentCell:refreshCell(data , idx)
    self.m_data = data
    local info = data.uinfo
    self.m_info = info
    self.ui.m_name:setString(info.name)
    self.ui.m_power:setString(CC_CMDITOA(data.power))
    self.ui.m_headIcon:removeAllChildren()
    local path = info.pic .. "_middle.png"
    local head = CCLoadSprite:createSprite(path, CCLoadSpriteType_HEAD_ICON_MIDDLE)
    head:setScale(0.8)
    self.ui.m_headIcon:addChild(head) 
    -- 判断是否是自己任命的玩家
    local findItem = nil
    local index = 0
    if self.m_ctrl.m_myPositionToUid then
        findItem,index = table.find(self.m_ctrl.m_myPositionToUid, function(cur)
            return cur == info.uid
        end)
    end
    self.ui.m_appointmentBtn:setVisible(true)
    self.ui.m_cancleBtn:setVisible(false)
    self.ui.m_tips:setString("")
    if findItem then
        self.ui.m_appointmentBtn:setVisible(false)
        self.ui.m_cancleBtn:setVisible(true)
    elseif data.position == tostring(SkyCampPosType.SKY_POS_OFFICIAL)  then
        self.ui.m_appointmentBtn:setVisible(false)
        self.ui.m_cancleBtn:setVisible(false)
        self.ui.m_tips:setString(getLang("52661068"))
    end
end
-- 任命
function SBFOfficalAppointmentCell:onAppointmentClick(pSender, event)
    if tonumber(self.m_ctrl.m_maxAppointCount) == self.m_ctrl.m_appointCount then
        LuaController:flyHint("", "", getLang("52661069")) 
        return
    end 
    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    local function callfunc()
        self.m_officalUid = self.m_data.uid
        SBFCampCtrl.getInstance():reqAppointOfficer(false,self.m_data.uid)
    end  
    local view = YesNoDialog3.create("", getLang("52661177"), callfunc, {oneBtnOK = true})      	
    PopupViewController:addPopupView(view)
end

-- 取消任命
function SBFOfficalAppointmentCell:onCancleClick(pSender, event)
    local function callfunc()
        self.m_officalUid = self.m_data.uid
        SBFCampCtrl.getInstance():reqAppointOfficer(true,self.m_data.uid)
    end  
    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
    local view = YesNoDialog3.create("", getLang("52661178"), callfunc, {oneBtnOK = true})      	
    PopupViewController:addPopupView(view)
end
-- 设置任命按钮状态
function SBFOfficalAppointmentCell:setAppointmentBtnSate()
    self.ui.m_appointmentBtn:setVisible(self.m_info.uid ~= id)
    self.ui.m_cancleBtn:setVisible(self.m_info.uid == id)
end
function SBFOfficalAppointment:create()
    CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	local view = SBFOfficalAppointment.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFOfficialAppointment_ui"):create(view, 0)
    if view:initView() then
       return view
    end
end
-- initView -- 初始化视图
function SBFOfficalAppointment:initView()
	self.m_campCtrl = SBFCampCtrl.getInstance()
    self.m_data = {}
    self:initTableView()
    self:showView()
    return true
end

function SBFOfficalAppointment:onEnter()
    self:setTitleName(getLang("52661066"))
    self.ui.m_titleTxt:setString(getLang("52661066"))
    UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshView, "APPOINTMENT_SUCCESS")
    registerScriptObserver(self, self.refSearchView, "LEADER_SEARCH_CALLBACK")
    registerScriptObserver(self, self.onSuccessOfficer, "skyFightHandler.appointOfficer")
end

function SBFOfficalAppointment:onExit()
	unregisterScriptObserver(self, "APPOINTMENT_SUCCESS")
    unregisterScriptObserver(self, "LEADER_SEARCH_CALLBACK")
    unregisterScriptObserver(self, "skyFightHandler.appointOfficer")
    --gNotifierCenter:ignoreScope(self)
end

function SBFOfficalAppointment:showView()
    --CCCommonUtilsForLua:setButtonTitle(self.ui.m_searchBtn, "搜索")
    self:initInputBox()
    self:refreshView()
end

function SBFOfficalAppointment:onSuccessOfficer()
    self:refreshView()
    self.ui.m_nums:setString((self.m_campCtrl.m_maxAppointCount-self.m_campCtrl.m_appointCount).."/"..self.m_campCtrl.m_maxAppointCount)
end

function SBFOfficalAppointment:refSearchView()
    self.m_data = {}
    for key, v in pairs(self.m_campCtrl.m_searchArray) do
        table.insert(self.m_data,v)
    end
    self.m_tableView:reloadData()
end

function SBFOfficalAppointment:refreshView()
    self.m_data = {}
    local leaderData = {}
    self:sortData(leaderData)

    for index = 1,3 do
        self.ui["m_name"..index]:setVisible(false)
    end 

    for key, v in pairs(leaderData) do
        self.ui["m_icon"..key]:setSpriteFrame(CCLoadSprite:call("loadResource", v.uinfo.pic..".png"))
        self.ui["m_name"..key]:setVisible(true)
        self.ui["m_name"..key]:setString(v.name)
    end
   
    self.m_tableView:reloadData()
    self.ui.m_nums:setString((self.m_campCtrl.m_maxAppointCount-self.m_campCtrl.m_appointCount).."/"..self.m_campCtrl.m_maxAppointCount)
    self.ui.m_numDes:setString(getLang("52661065"))
    self.ui.m_numDes:setPositionX(0)
    self.ui.m_nums:setPositionX(self.ui.m_numDes:getContentSize().width + 5)
    self.ui.m_numNode:setContentSize(self.ui.m_numDes:getContentSize().width + 5 + self.ui.m_nums:getContentSize().width)
    self.ui.m_numNode:setPositionX(self:getContentSize().width/2)
end
-- 排序 自己任命的官员>未任命的玩家>其他领袖任命的玩家
function SBFOfficalAppointment:sortData(leaderData)
    local data = {}
    for i = 1, 3, 1 do
        data[i] = {}
    end
    for key, v in pairs(self.m_campCtrl.m_OfficialAppointment) do
        if tonumber(v.position) == SkyCampPosType.SKY_POS_LEADER then
            table.insert(leaderData,v)
        else
            
            --table.insert(self.m_data,v)
            if tonumber(v.position) == SkyCampPosType.SKY_POS_OFFICIAL then            
                local findItem = nil
                local index = 0
                if self.m_campCtrl.m_myPositionToUid then
                    findItem,index = table.find(self.m_campCtrl.m_myPositionToUid, function(cur)
                        return cur == v.uid
                    end)
                end
                if findItem then
                    table.insert(data[1],v)
                else
                    table.insert(data[3],v)
                end
               
            elseif tonumber(v.position) == SkyCampPosType.SKY_POS_NORMAL then
                table.insert(data[2],v)
            end
        end
    end

    for key, v in pairs(data) do
        for key, _v in pairs(v) do
            table.insert(self.m_data,_v)
        end
    end
end

function SBFOfficalAppointment:initTableView()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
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
function SBFOfficalAppointment:initInputBox()
    self.ui.m_inputBase:removeAllChildren()
    local _inputSize = self.ui.m_inputBase:getContentSize()
	local _inputPic = CCLoadSprite:call("createScale9Sprite", "clash_overview_bg_di.png")
    _inputPic:setContentSize(_inputSize)
    _inputPic:setInsetBottom(1)
    _inputPic:setInsetTop(1)
    _inputPic:setInsetRight(1)
    _inputPic:setInsetLeft(1)
    _inputPic:setVisible(false)
    _inputPic:setAnchorPoint(cc.p(15,0.5))

    local inputBox = CCEditBox:create(_inputSize,_inputPic)
    inputBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY)
    inputBox:setMaxLength(30)
    inputBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    inputBox:setPosition(ccp(0, _inputSize.height/2))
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
    self.m_inputBox:registerScriptEditBoxHandler(editCB)
end

function SBFOfficalAppointment:editBoxReturn()
    local value = self.m_inputBox:getText()
    if value == "" then
        self:refreshView()
        --self.m_inputBox:setText(getLang('9442071'))
    end
end

function SBFOfficalAppointment:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    local  cell = SBFOfficalAppointmentCell:create(self.ui.m_listNode) 
    if cell then
        cell:refreshCell(self.m_data[luaIdx],luaIdx)
        self.m_cellTbl[idx] = cell
    end
	return cell
end

function SBFOfficalAppointment:numberOfCellsInTableView()
    return math.ceil(#self.m_data / 4)
end

function SBFOfficalAppointment:numberOfGridsInCell()
    return 4
end

function SBFOfficalAppointment:gridSizeForTable()
    return 154, 270
end

function SBFOfficalAppointment:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end

function SBFOfficalAppointment:onSearchClick()
    local nameTxt = self.m_inputBox:getText()
    if nameTxt == getLang('9442071') or nameTxt == "" then
        return
    end
    self.m_campCtrl:reqPresentSearch(nameTxt)
end

function SBFOfficalAppointment:onHelpClick(pSender, event)
	--FaqHelper:call("showSingleFAQ", "45337")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleStageIllustrate"):create(getLang("52661406"),{textColor=cc.c3b(184,172,132),ccb="SBFSkyBattleStageIllustrateNew.ccb"})
    PopupViewController:addPopupView(view)
end
return SBFOfficalAppointment
