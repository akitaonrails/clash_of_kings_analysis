--hxq 任务列表通用显示文件
local MergeServerCommonTaskView = class("MergeServerCommonTaskView",
    function (  )
        return cc.Layer:create()
    end
)
MergeServerCommonTaskView.__index = MergeServerCommonTaskView

--任务主题
local TaskThemeNode = class("TaskThemeNode",
    function()
        return cc.Node:create()
    end
)

function MergeServerCommonTaskView:create(viewSize,taskData,type)
    dump("hxq MergeServerCommonTaskView:create......")
    local view = MergeServerCommonTaskView.new()
    Drequire("game.activity.MergeServerActivity.MergeServerCommonTaskView_ui"):create(view,0,viewSize)
    if view:initView(taskData,type) then
        return view
    end
end


function MergeServerCommonTaskView:initView(taskData,type)
    if not self:checkParams(taskData) then
        return false
    end

    if nil == type then
        self.m_type = 0
    else
        self.m_type = type
    end
    if self.m_type == 0 then
        self.ui.m_themeNode:setPositionY(self.ui.m_themeNode:getPositionY()+60)
        local o_size = self.ui.m_listTableView:getViewSize()        
        self.ui.m_listTableView:setViewSize(cc.size(o_size.width,o_size.height+60))
        local pos_y = self.ui.m_listTableView:getPositionY()
    end

    local cellSizeForTable = function(tab, idx)
        return self:setCellSize(tab, idx)
    end
    self.ui.m_listTableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.theme_y = self.ui.m_themeNode:getPositionY()

    self.taskData = taskData --包含theme,cell数据  

  
    self.themeTbl = {} --任务主题 key->index
    self.themeCount = 0
    self.selectIndex = 0
    self:setData(taskData)
 

    return true
end

--检查一下传入的参数正确性
function MergeServerCommonTaskView:checkParams(taskData)
    local res = true
    if nil == taskData then
        dump("MergeServerCommonTaskView:checkParams taskData is nil")
        return false
    end   

    if not taskData.taskArr then
        dump("taskData.taskArr is nil")
        res = false
    end
    return res
end


--封装数据
function MergeServerCommonTaskView:setData(taskData)
    self.taskData = taskData

    dump(taskData,"MergeServerCommonTaskView:setData")
    local taskXmlData = CCCommonUtilsForLua:getGroupByKey("new_merge_activity_task") --任务表
   
    --分主题
    local taskArr = taskData.taskArr
    local tempTbl={}
    local rewardTbl = {}
    for k,v in pairs(taskArr) do
        local id = v.taskId
        local process = atoi(v.process)
        local targetNum = atoi(v.targetNum)
        local info = taskXmlData[id]
        local rewardId = v.rewardId
        local state = atoi(v.state)
        if rewardId then
            rewardTbl[rewardId] = rewardId
        end
        if info then
            info.process = process
            info.targetNum = targetNum
            info.rewardId = rewardId
            info.state = state
            info.getRewardFunc = v.getRewardFunc
            info.parent = self
            if self.m_type == 1 then
                local themeId = info.themeid
                if tempTbl[themeId] == nil then
                    tempTbl[themeId] = {}
                    tempTbl[themeId].taskArr = {}
                end                
                table.insert( tempTbl[themeId].taskArr, info)
            else
                if nil == tempTbl.taskArr then
                    tempTbl.taskArr = {}
                end
                table.insert( tempTbl.taskArr, info)
            end
        else
            dump(id,"there is no taskID in 'open_server_task' :")
        end
    end

    self.themeCount = 0
    self.themeTbl = {}
    local function sortByIndex(a,b)
        return tonumber(a.index) < tonumber(b.index)
    end
    
    if self.m_type == 1 then
        for k,v in pairs(tempTbl) do
            local key = k
            local index = CCCommonUtilsForLua:getPropByIdGroup("new_merge_activity_theme", key, "index")
            local dialogId = CCCommonUtilsForLua:getPropByIdGroup("new_merge_activity_theme", key, "dialogid")
            v.themeId = key
            v.index = tonumber(index)
            v.dialogId = dialogId
            local taskArr = v.taskArr
            table.sort( taskArr, sortByIndex )
            table.insert( self.themeTbl,v)
            self.themeCount = self.themeCount + 1
        end
    else
        local taskArr = tempTbl.taskArr
        table.sort( taskArr, sortByIndex )
        table.insert( self.themeTbl,tempTbl)
    end

    table.sort( self.themeTbl, sortByIndex)
    local rewardArr = {}
    for k,v in pairs(rewardTbl) do
        table.insert( rewardArr, v )
    end
    dump(rewardArr,"hxq rewardArr is ")
    GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)


    self:setTitleNode()
end

function MergeServerCommonTaskView:setTitleNode()
    if self.m_type ~= 1 then
        dump(self.themeTbl,"hxq self.themeTbl is ")
        local taskData = self.themeTbl[1].taskArr
        self.selectIndex = 1
        self.ui:setTableViewDataSource("m_listTableView",taskData)
        return 
    end

    if self.themeCount <= 1 then
        dump("error~~~~ check themeTbl")
        return
    end
    local node_width = 610/self.themeCount
    local node_height = 60
    -- if self.themeCount == 2 then
    --     node_height = 60
    -- elseif self.themeCount > 2 then
    --     node_height = 60
    --     -- self.ui.m_themeNode:setPositionY(self.theme_y + 10)     
    -- end
    local node_size = cc.size(node_width,node_height)
    self.ui.m_topNode:removeAllChildren()
    self.ui.m_topSprNode:removeAllChildren()
    local pos_x = 0

    --创建缝线
    local function createLineSpr()
        local spr = CCLoadSprite:createSprite("DEC_fengexian03.png")
        spr:setAnchorPoint(ccp(0.5,0.5))
        spr:setPosition(ccp(pos_x+1,node_height/2))
        if self.themeCount > 2 then
            spr:setScaleY(35/69)
            spr:setOpacity(255*0.2)
        end        
        self.ui.m_topSprNode:addChild(spr)
    end

    --创建themeNode
    --dump(self.themeTbl,"self.themeTbl----------")
    for k, v in pairs(self.themeTbl) do
        v.size = node_size
        v.parent = self
        v.new_index = k
        local node = TaskThemeNode:create(v)
        self.ui.m_topNode:addChild(node)
        node:setPositionX(pos_x)
        node:setTag(k)
        node:onClickSelf(false)
        pos_x = pos_x + node_width

        if k ~= self.themeCount then --如果是最后一个，不加缝线
            createLineSpr()
        end
        
        if k == 1 then
            node:onClickSelf(true)
        end
    end
end

--根据reward数组大小来选择cell尺寸
function MergeServerCommonTaskView:setCellSize(tab, idx)
    local width = 640
    local height = 139
    local data = self.themeTbl[self.selectIndex]  
    local index = idx + 1
    if data and data.taskArr[index] then
        local rewardId = data.taskArr[index].rewardId
        local rwd = GlobalData:call("getCachedRewardData", rewardId)
        local rwdData = arrayToLuaTable(rwd)
        data.taskArr[index].rewardNum = #rwdData
        if #rwdData > 5 then
            height = 135 * 1.8
        end
    end
    return width,height
end

--点击任务主题
function MergeServerCommonTaskView:onClickTheme(index)
    for i=1,self.themeCount do
        if i ~= index then
            local themeNode = self.ui.m_topNode:getChildByTag(i)
            if themeNode then
                themeNode:onClickSelf(false) --必须是false
            end
        end
    end
    local data = self.themeTbl[index]

    if data then
        local taskArr = data.taskArr
         dump(taskArr,"self.themeTbl-------")
        self.selectIndex = index 
        self.ui:setTableViewDataSource("m_listTableView",taskArr)
       
    end
end

function MergeServerCommonTaskView:getRewardDataBack()
    dump("hxq MergeServerCommonTaskView:getRewardDataBack")
    --默认打开第一个任务主题
    local node = self.ui.m_topNode:getChildByTag(1)
    if node then      
        node:onClickSelf(true)
    end
end

function MergeServerCommonTaskView:onEnter()  
    registerScriptObserver(self,self.getRewardDataBack,"MSG_GET_MULTY_REWARD_DETAIL_BACK")	
end

function MergeServerCommonTaskView:onExit()
    unregisterScriptObserver(self,"MSG_GET_MULTY_REWARD_DETAIL_BACK") 
end





-------------/////////////////////////////////////////////////////////--------------
                                --副标题--
-------------/////////////////////////////////////////////////////////--------------


--info: index 主题顺序 ID:dialogID size:尺寸 parent
function TaskThemeNode:create(info)
   
    local node = TaskThemeNode.new()
    if node:initNode(info) then
        return node
    end
end

function TaskThemeNode:initNode(info)
    local name = info.dialogId
    self.index = info.new_index
    self.size = info.size
    self.parent = info.parent
    self.taskArr = info.taskArr   

    --创建button
    self.menuItem = cc.ControlButton:create()
	self.menuItem:setPreferredSize(self.size)
	self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BTN_yeqian02.png"), CCControlStateNormal);
    self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BTN_yeqian01.png"), CCControlStateHighlighted);
    self.menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "BTN_yeqian01.png"), CCControlStateDisabled);
    self.menuItem:setAnchorPoint(ccp(0,0))
    self.menuItem:setPosition(ccp(0,0))
	self:addChild(self.menuItem)
	self.menuItem:addHandleOfControlEvent(function(eventName, sender) self:onClickSelf(true) end, CCControlEventTouchUpInside)

    --创建name
    self.txt = CCLabelIF:call("create1", getLang(name))
    self.txt:call("setColor", cc.c3b(255, 255, 255))
    self.txt:call("setFontSize", 18)
    self.txt:call("setAnchorPoint",ccp(0.5, 0.5))
    self.txt:call("setDimensions", self.size.width, self.size.height)
    self.txt:setPosition(ccp(self.size.width/2,self.size.height/2))
    self:addChild(self.txt)
    self:changeTipsNum()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    return true
end

function TaskThemeNode:changeTipsNum()
    self.tipNum = 0

  
    for k,v in pairs(self.taskArr) do
        local process = tonumber(v.process)
        local targetNum = tonumber(v.targetNum)
        local state = v.state
        if state == 2 and process >= targetNum then
            self.tipNum = self.tipNum + 1
        end
    end
    self:removeChildByTag(19)
    self:removeChildByTag(20)
    --创建tipNum
    if self.tipNum > 0 then
        local tipSpr = CCLoadSprite:createSprite("BG_tishidiban.png")
        tipSpr:setTag(19)
        tipSpr:setPosition(ccp(self.size.width-20, self.size.height-20))
        self:addChild(tipSpr)
        self.tipLabel = CCLabelIF:call("create1", tostring(self.tipNum))
        self.tipLabel:setPosition(ccp(self.size.width-20, self.size.height-18))
        self.tipLabel:call("setColor", cc.c3b(25, 25, 25))
        self.tipLabel:call("setFontSize", 18)
        self:addChild(self.tipLabel)
        self.tipLabel:setTag(20)
    end
end

function TaskThemeNode:onEnter()
    registerScriptObserver(self, self.changeTipsNum, "MergeServerPrepareTaskView:refreshUI")
end

function TaskThemeNode:onExit()
    unregisterScriptObserver(self,"MergeServerPrepareTaskView:refreshUI")
end

function TaskThemeNode:onClickSelf(isOnClick)
    if self.parent then
        if isOnClick then
            self.parent:onClickTheme(self.index)
            self.menuItem:setEnabled(false)
            self.txt:call("setColor", cc.c3b(255, 255, 255))
        else
            self.menuItem:setEnabled(true)
            self.txt:call("setColor", cc.c3b(147, 147, 147))
        end
    end
end

return MergeServerCommonTaskView
