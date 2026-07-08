--@Description: 新召回活动主界面，包含上方子活动列表部分，下方子界面主题部分
--@Author: HanXiaoQiang
--@Date: 2020-04-21 11:39:23
--@LastEditTime: 2020-04-21 11:42:53
--@LastEditors: HanXiaoQiang

local CallFriendsMainView = class("CallFriendsMainView", PopupBaseView)

function CallFriendsMainView:ctor(  )    
    self.ctl = require("game.callFriends_v2.CallFriendsMainController"):getInstance()
    CCLoadSprite:call("loadDynamicResourceByName", CALL_FRIENDS_V2_RES.MAIN)
end

--@description:根据参数跳转不同子界面 
--@param : index
--@return: view
function CallFriendsMainView:create( param )
    local view = CallFriendsMainView.new()    
    Drequire("game.callFriends_v2.CallFriendsMainView_ui"):create(view)
    if view:initView(param) then
        return view 
    end
end

function CallFriendsMainView:initView( param )
    self.initParams = param
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self:initHeadTableView()
    return true
end

function CallFriendsMainView:onEnter()
    self:setTitleName(getLang("45005626"))    
    registerScriptObserver(self,self.openViewByType,CALL_FRIENDS_MAIN_NOTIFI.JUMP_BY_TYPE)
    registerScriptObserver(self,self.initHeadTableView,CALL_FRIENDS_MAIN_NOTIFI.REFRESH_VIEW)
end

function CallFriendsMainView:onExit()
    unregisterScriptObserver(self,CALL_FRIENDS_MAIN_NOTIFI.JUMP_BY_TYPE)
    unregisterScriptObserver(self,CALL_FRIENDS_MAIN_NOTIFI.REFRESH_VIEW)
    self:resetCellSelectedState()  
end

function CallFriendsMainView:resetCellSelectedState()
    if self._curSelectIndex then
        for k,v in pairs(self._cellTVData or {}) do
            v:setSelectState(false)
        end
    end
end

function CallFriendsMainView:onTouchBegan(x,y)
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        return true
    end
end

--@description:初始化cellData数据，并展示一个cell 
--@param : nil
--@return: nil
function CallFriendsMainView:initHeadTableView()
    self._curSelectIndex = self._curSelectIndex or nil
    self._curLayer = self._curLayer or nil
    self._cellTVData = self.ctl:getShowCellTVData()
    
    self.ui:setTableViewDataSource("m_headTableView", self._cellTVData)
    local cell = self:getFirstShowViewCell()
    if cell then
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end


--@description:获取当前页面首先应该展示的cell
--@param : nil
--@return: cell
function CallFriendsMainView:getFirstShowViewCell()   
    local cellIndex = 0
    if self.initParams and self.initParams.type and self._cellTVData then
        for k,v in pairs(self._cellTVData) do 
            if v and v:getObjType() == self.initParams.type then
                cellIndex = k - 1
            else
                v:setSelectState(false)
            end
        end
    elseif self._cellTVData then
        for k,v in ipairs(self._cellTVData) do 
            if v:getSelectState() then
                cellIndex = k - 1
                break
            end
        end
    end
    if cellIndex >= 4 then
        local max_offx = self.ui.m_headTableView:getViewSize().width - self.ui.m_headTableView:getContentSize().width
         self.ui.m_headTableView:setContentOffset(cc.p(math.max( -142*(cellIndex+1-3),max_offx),0))
    end
    local cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
    return cell
end


--@description:cell点击事件处理 
--@param : nil
--@return: nil
function CallFriendsMainView:tableCellTouched(tab, cell)
    local curCtl = cell:getController()    
    if self._curSelectIndex and curCtl and curCtl:getSelectState() then
        return
    end    
    if self._curSelectIndex and self._cellTVData[self._curSelectIndex] then
        local oldCell = tab:cellAtIndex(self._curSelectIndex - 1)
        self._cellTVData[self._curSelectIndex]:setSelectState(false)
        if oldCell then
            oldCell:setSelectState(false)
        end
    end
    self._curSelectIndex = curCtl:getIndex()    
    if self._curLayer then
        self._curLayer:removeFromParent()
        self._curLayer = nil
    end
    cell:setSelectState(true)
    self._curLayer = curCtl:createView(self.contentViewSize)
    if self._curLayer then
        self.ui.m_contentNode:addChild(self._curLayer)
        if self._curLayer.positionYInMainView then
            self._curLayer:setPositionY(self._curLayer.positionYInMainView)
        end 
    end
end

--跳转界面
function CallFriendsMainView:openViewByType(obj)
    if obj == nil then
        return
    end
    local type = obj:getValue()
    local index
    for k,v in pairs(self._cellTVData) do
        if v:getObjType() == type then
            index = k
            break
        end
    end
    if index then
        local cell = self.ui.m_headTableView:cellAtIndex(index-1)
        if cell then
            self:tableCellTouched(self.ui.m_headTableView, cell)
        end
    end
end

return CallFriendsMainView