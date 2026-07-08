---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 搜索视图
---------------------------------------------------------------------------------------------
local PveSearchView = class("PveSearchView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveSearchView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    utils.getExtendClass( "Template_ui" ):create(self,"PveSearchView.ccbi",0,nil,true,{
        'onFindBtnClick'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveSearchView:initView()
    registerTouchHandler(self)
    self.ui.m_info1Label:setString(getLang('682167'))
    self.ui.m_info4Label:setString(getLang('52034527'))
    self:call("setModelLayerOpacity", 0)
    self.m_pveSearchMgr = PveSearchMgr.getInstance()
    self.m_commond = self.m_pveSearchMgr:getSearchCommond()
    self.m_query = self.m_pveSearchMgr:getSearchQuery()
    self.m_commond:loadLocalData()
    self:initTableView()
    self.m_selectIdx = 1
    self:refreshView()
    self:refreshSelect(1)
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 点击开始
---------------------------------------------------------------------------------------------
function PveSearchView:onTouchBegan(x, y)
    self.startX = x
    self.startY = y
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 点击移动
---------------------------------------------------------------------------------------------
function PveSearchView:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 点击结束
---------------------------------------------------------------------------------------------
function PveSearchView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x, y) then
        if not isTouchTriggered(x, y, cc.p(self.startX, self.startY)) then
            return
        end
        self:fadeOutAndClose()
    end
end
---------------------------------------------------------------------------------------------
-- fadeOutAndClose -- 渐隐并关闭
---------------------------------------------------------------------------------------------
function PveSearchView:fadeOutAndClose()
    local move = cc.MoveTo:create(0.33, ccp(320, -380))
    local callfunc = cc.CallFunc:create(self.onAniFadeOutEnd)
    local sequence = cc.Sequence:create(move, callfunc)
    self.ui.m_mainNode:stopAllActions()
    self.ui.m_mainNode:runAction(sequence)
end
---------------------------------------------------------------------------------------------
-- onAniFadeOutEnd -- 渐隐结束
---------------------------------------------------------------------------------------------
function PveSearchView:onAniFadeOutEnd()
    PopupViewController:call("removeAllPopupView")
end
---------------------------------------------------------------------------------------------
-- onFindBtnClick -- 点击搜索按钮
---------------------------------------------------------------------------------------------
function PveSearchView:onFindBtnClick()
    if not self.m_data then
        return
    end
    local selectData = self.m_data[self.m_selectIdx]
    if selectData.realLevel then
        local realTbl = string.split(selectData.realLevel, ';')
        self.m_commond:reqTileFind(selectData.subType, realTbl[self.m_selectNum], true)
    else
        self.m_commond:reqTileFind(selectData.subType, self.m_selectNum, true)
    end
    PopupViewController:call("removeAllPopupView")
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveSearchView:refreshView()
    local data = self.m_query:getLocalConfig()
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    local cellData = {}
    for _,v in ipairs(data) do
        table.insert(cellData, {
            searchData = v,
            parentView = self
        })
    end
    self:setTableViewDataSource('m_listView', cellData)
end
---------------------------------------------------------------------------------------------
-- refreshSelect -- 刷新选择
---------------------------------------------------------------------------------------------
function PveSearchView:refreshSelect(idx)
    self.ui.m_barRoot:removeAllChildren()
    local curSelectConfig = self.m_data[idx]
    self.m_selectNum = 1
    -- local params = {
    --     progImg = "bg_xuetiao_2.png",
    --     bgImg = "bg_xuetiao_di_1.png",
    --     thumbImg = "icon_03_1.png",
    --     editImage = "bg_di_02_1.png",
    --     addImg = "icon_02_1.png",
    --     subImg = "icon_01_1.png",
    --     editSize = cc.size(110,30),
    -- }
    local inputNumber = utils.getExtendClass( 'inputNumber',true ):create({1,atoi(curSelectConfig.maxLevel)}, nil, self.m_selectNum, params)
    inputNumber.m_editNode:setPositionX(150)
    inputNumber.m_numNode:setPositionX(20)
    inputNumber:getNumberChangeEvent():add(self.onNumberChange,self)
    inputNumber.m_addSpr:setScale(1)
    inputNumber.m_subSpr:setScale(1)
    inputNumber.m_sprBg:setVisible(false)
    inputNumber.m_editBox:setFontColor(cc.c3b(255,228,138))
    self.ui.m_barRoot:addChild(inputNumber)
    self.m_inputNumber = inputNumber

    self.ui.m_info3Label:setString('/' .. curSelectConfig.maxLevel)
    self.m_selectIdx = idx
end
---------------------------------------------------------------------------------------------
-- onNumberChange -- 进度条回调
---------------------------------------------------------------------------------------------
function PveSearchView:onNumberChange()
    self.m_selectNum = self.m_inputNumber:getNumber()
end
---------------------------------------------------------------------------------------------
-- checkSelectByIdx -- 根据索引获取是否选中
---------------------------------------------------------------------------------------------
function PveSearchView:checkSelectByIdx(idx)
    return self.m_selectIdx == idx
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveSearchView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.PVE2023.PveSearch.View.PveSearchCell", cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 5, "PveSearchCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview
---------------------------------------------------------------------------------------------
function PveSearchView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end
return PveSearchView
