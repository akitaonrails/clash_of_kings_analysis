-- 年夜饭捐献界面
local NewYearDinnerDonate = class('NewYearDinnerDonate', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local NewYearDinnerController = require('game.activity.NewYearDinner.NewYearDinnerController')
local NewYearDinnerCell = class("NewYearDinnerCell", CCTableViewCell)
local NewYearDinnerOwnerCell = class("NewYearDinnerOwnerCell", CCTableViewCell)

function NewYearDinnerDonate:create(cityIndex)
    CCLoadSprite:call("loadDynamicResourceByName", "NewYearDinner_face")
    local view = NewYearDinnerDonate.new()
    CCBLoadFile('NewYearDinnerDonate', view)
    if view:initView(cityIndex) then
        return view
    end
end

function NewYearDinnerDonate:initView(cityIndex)
    if not self:init(true, 1) then
        return false
    end
    self.control = NewYearDinnerController:getInstance()
    if not self.control:isOpen() then
        return false
    end
    registerNodeEventHandler(self)
    self.cityIndex = cityIndex;

    --联盟菜品
    self.m_allianceDinnerList = {}
    self.m_allianceDinnerCells = {}

    self.m_dinnerList = {}
    self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})

    --确定
    self.m_lblDonate:setString(getLang('52666029'))--52512577
    self.m_titleTxt:setString(self.control:getObjName())
    return true
end

function NewYearDinnerDonate:updateView()
    --time
    local marchTime = tonumber(self.control:getDataByKey('marchTime') or 60000)/1000
    self.m_lblTime:setString(CC_SECTOA(marchTime))

    self.m_allianceDinnerList = self.control:getAllianceDishes()
    self:updateAllianceDinner()

    self.m_dinnerList = self.control:getOwnerDishes()
    Utils.reloadData(self.m_tableView)

    self:updateScore()
end

--刷新联盟菜品
function NewYearDinnerDonate:updateAllianceDinner()
    for i,v in ipairs(self.m_allianceDinnerList) do
        local cell = self.m_allianceDinnerCells[i]
        if not cell then
            cell = NewYearDinnerCell:create()
            self.m_allianceDinnerCells[i] = cell
            self.m_nodeDinner:addChild(cell)
            local x = math.floor((i-1)%5)*94
            local y = -(math.floor((i-1)/5))*110
            cell:setPosition(ccp(x,y))
        end
        cell:refreshCell(v, i)
    end
end
--刷新积分
function NewYearDinnerDonate:updateScore()
    -- m_lblScore
    local sumScore = 0
    for i,v in ipairs(self.m_dinnerList) do
        sumScore = sumScore + tonumber(v.current)*tonumber(v.cfg.score)
    end
    --52512576=贡献菜品积分：{0}
    local scoreDialogId = self.control:isDinnerNewYear() and "52512576" or "80000479"
    self.m_lblScore:setString(getLang(scoreDialogId, sumScore))

    self.m_btnDonate:setEnabled(sumScore>0)
end

function NewYearDinnerDonate:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = NewYearDinnerOwnerCell:create()
    end
    cell:refreshCell(self.m_dinnerList[idx+1], idx)
    return cell
end

function NewYearDinnerDonate:numberOfCellsInTableView(tab)
    return #self.m_dinnerList
end

function NewYearDinnerDonate:cellSizeForTable(tab, idx)
    return 640, 96
end

function NewYearDinnerDonate:onClickDonate()
    -- 捐献
    local res = CCArray:create()
    for i,v in ipairs(self.m_dinnerList) do
        if v.current>0 then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create(tostring(v.itemId)), 't')
            dict:setObject(CCInteger:create(v.current), 'v')
            res:addObject(dict)
        end
    end
    local isLowVersion = self.control:isLowVersion()
    if isLowVersion then
        self.control:reqDonate(res)
        PopupViewController:call("goBackPopupView")
    else
        self.control:reqWorldMarch(self.cityIndex, MarchMethodType.WORLD_TERRITORY_DINNER_TABLE_DONATE, res)
        PopupViewController:call("removeAllPopupView")
    end
end

function NewYearDinnerDonate:onClickMain()
    -- 跳转主界面
    self.control:openMainView()
end

function NewYearDinnerDonate:onEnter()
    gNotifierCenter:listen(Events.NewYearDinnerOnData, self.updateView, self)
    gNotifierCenter:listen(Events.NewYearDinnerUpdateDonateScore, self.updateScore, self)

    self.control:reqData()
end

function NewYearDinnerDonate:onExit()
    gNotifierCenter:ignoreScope(self)
end


-----------------NewYearDinnerCell-------------
-- 联盟菜谱
function NewYearDinnerCell:create()
    local cell = NewYearDinnerCell.new()
    CCBLoadFile("NewYearDinnerCell2", cell)
    cell:initCell()
    return cell
end

function NewYearDinnerCell:initCell()
    self:initTouchFuncs()
end

function NewYearDinnerCell:refreshCell(info, idx)
    self.m_info = info
    local data = info.data
     self.itemId = data.disheId
    LibaoCommonFunc.createItemInfoShow({type=0,itemId= self.itemId}, self.m_nodeItem, 84, nil, nil, nil, false)
    --进度
    self.m_lblProgress:setString(info.data.disheCount..'/'..info.cfg.disheCount)
    local color = cc.RED
    if info.active then
        color = cc.GREEN
        --52512575=已激活
        self.m_lblProgress:setString(getLang('52512575'))
    end
    self.m_lblProgress:setColor(color)
end

function NewYearDinnerCell:initTouchFuncs()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

end

function NewYearDinnerCell:onTouchBegan(x, y)

    if  touchInside(self.m_iconBgSpr, x, y) then
        return true
    end
    return true
end

function NewYearDinnerCell:onTouchMoved(x, y)
    return true
end

function NewYearDinnerCell:onTouchEnded(x, y)

    if  touchInside(self.m_iconBgSpr, x, y) then
        local ItemGetMethodView = require("game.CommonPopup.ItemGetMethodView")
        local view = ItemGetMethodView:create(self.itemId)
        if view then 
            PopupViewController:call("addPopupView", view)
        end 
        
    end
    
end 
----------NewYearDinnerOwnerCell------------------
--我的菜谱
function NewYearDinnerOwnerCell:create()
    local cell = NewYearDinnerOwnerCell.new()
    CCBLoadFile('NewYearDinnerOwnerCell', cell)
    cell:initView()
    return cell
end

function NewYearDinnerOwnerCell:initView()
    --最大数量、当前数量
    self.m_maxNum = 100
    self.m_currNum = 0
    local progressWidth = 210
    --滑动条、输入框
    local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(progressWidth/2,26))
    m_sliderBg:setContentSize(CCSize(progressWidth,26))
    
    local proSp = CCLoadSprite:call("createSprite", "Common666_1tili.png")
    local thuSp = CCLoadSprite:call("createSprite", "huadongtiao1.png")
    
    self.m_slider = CCSliderBar:call("createSlider", m_sliderBg, proSp, thuSp)
    self.m_slider:setProperty("isPrecies", true)
    self.m_slider:setMinimumValue(0)
    self.m_slider:call("setProgressScaleX", progressWidth/proSp:getContentSize().width)
    self.m_slider:setTag(1)
    self.m_slider:call("setLimitMoveValueEx", 25)
    self.m_slider:addHandleOfControlEvent(function(pSender) self:valueChange(pSender) end, CCControlEventValueChanged)
    self.m_sliderNode:addChild(self.m_slider)

    local editSize = self.m_editNode:getContentSize()
    self.m_editBox = CCEditBox:create(editSize, CCLoadSprite:call("createScale9Sprite", "BG_tanchukuang02.png"))
    self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_editBox:setText("0")
    self.m_editBox:setMaxLength(12)
    self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_editBox:setPosition(ccp(editSize.width/2, editSize.height/2))
    self.m_editNode:addChild(self.m_editBox)

    local function editCB (strEventName, pSender)
        if tostring(pSender) == "began" then
            --光标进入，选中全部内容
            self:editBoxEditingDidBegin()
        elseif tostring(pSender) == "ended" then

        elseif tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用     
        end
    end
    self.m_editBox:registerScriptEditBoxHandler(editCB)

    self.m_subBtn:setSwallowsTouches(false)
    self.m_addBtn:setSwallowsTouches(false)
end

function NewYearDinnerOwnerCell:valueChange(pSender)
    local value = self.m_slider:getValue()
    value = math.round(value)
    
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self:updateScore()
end

function NewYearDinnerOwnerCell:checkValue(value)
    value = math.max(0, math.min(value, self.m_maxNum))
    self.m_currNum = value
    self.m_editBox:setText(self.m_currNum)
    self.m_slider:setValue(self.m_currNum)
    self:updateScore()
end

function NewYearDinnerOwnerCell:updateScore()
    self.m_info.current = self.m_currNum
    gNotifierCenter:trigger(Events.NewYearDinnerUpdateDonateScore)
end

-- 开始编辑
function NewYearDinnerOwnerCell:editBoxEditingDidBegin(editBox)
    CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
end

function NewYearDinnerOwnerCell:editBoxReturn()
    local value = tonumber(self.m_editBox:getText())
    value = tonumber(value)
    self:checkValue(value)
end

function NewYearDinnerOwnerCell:onSubClick(pSender)
    CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
    self:checkValue(self.m_currNum-1)
end

function NewYearDinnerOwnerCell:onAddClick(pSender)
    CCSafeNotificationCenter:postNotification("msg_close_challengePopView")
    self:checkValue(self.m_currNum+1)
end

function NewYearDinnerOwnerCell:refreshCell(info, idx)
    self.m_info = {}
    self.m_idx = idx
    self.m_maxNum = info.count
    self.m_slider:setMinimumValue(0)
    self.m_slider:setMaximumValue(self.m_maxNum)
    self.m_info = info
    self.m_currNum = info.current
    local itemId = info.itemId
    LibaoCommonFunc.createItemInfoShow({type=0,itemId=itemId}, self.m_nodeItem, 66, nil, nil, nil, true)

    self:checkValue(info.current)
end


return NewYearDinnerDonate