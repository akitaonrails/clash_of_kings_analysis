---------------------------------------------------------------------------------------------
-- 模块 : COK - 我要变强 
-- 描述 : 我要变强视图类
---------------------------------------------------------------------------------------------
local GuideGrowLayer = class("GuideGrowLayer", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local GuideGrowCtl = require("game.GuideGrow.GuideGrowCtl").getInstance()
local OFFSET_X = 30
------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function GuideGrowLayer:ctor(params)
    local viewSize = params.viewSize
    CCLoadSprite:call("doResourceByCommonIndex", 1, true)
    CCLoadSprite:call("loadDynamicResourceByName", "GuideGrow_face")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
    HeroBadgeController:getInstance():loadBadgeRes()
    CCLoadSprite:call("loadDynamicResourceByName", "equipment")
    utils.getExtendClass( "Template_ui" ):create(self,"GuideGrowLayer.ccbi",0,viewSize,true,{
        "onClickCloseTalk","onClickHideBtn"
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function GuideGrowLayer:initView()
    self.cur1LevelTap = 1
    self.ui.m_lbTitle:setString(getLang("52381226"))
    self.ui.m_lb1:setString(getLang("52381221"))
    self.ui.m_lb2:setString(getLang("52381222"))
    self.isHideBtn = GuideGrowCtl:getLocalRecord(GuideGrowCtl:getLocalKeyHideBtn())
    self.isCloseTalk = GuideGrowCtl:getLocalRecord(GuideGrowCtl:getLocalKeyCloseTalk())
    self.ui.m_sprHideBtn:setVisible(  self.isHideBtn)
    self.ui.m_sprCloseTalk:setVisible( self.isCloseTalk)
    self:refreshMainBtn()
    return true
end
---------------------------------------------------------------------------------------------
--  一级按钮触摸回调
---------------------------------------------------------------------------------------------
function GuideGrowLayer:tableCellMainBtnTouched(tab, cell)
    if not cell then
        return
    end
    local idx = cell:getIdx() + 1
    if idx == self.cur1LevelTap then return end
    self:setMainBtnSelect(self.cur1LevelTap,false)
    self:setMainBtnSelect(idx,true)
    self.cur1LevelTap = idx
    self:refreshMainBtn()
end
---------------------------------------------------------------------------------------------
--  创建一级标题TableView
---------------------------------------------------------------------------------------------
function GuideGrowLayer:refreshMainBtn()
    if not self.mainConfig then
        self.mainConfig = GuideGrowCtl:getGuideGrowMainConfig()
        TableViewSmoker:createView(self.ui, "m_TBMainBtn", "game.GuideGrow.GuideGrowMainBtn", 0, 5,"GuideGrowMainBtn")
        self.ui.m_TBMainBtn:registerScriptHandler(function(tab, cell) 
        self:tableCellMainBtnTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.ui.m_TBMainBtn:setDelegate()
    end
    self:setMainBtnSelect(self.cur1LevelTap,true)
    TableViewSmoker:refreshTableView(self.ui, "m_TBMainBtn", self.mainConfig)
    self:refreshTap()
   
end
---------------------------------------------------------------------------------------------
--  创建二级TableView
---------------------------------------------------------------------------------------------
function GuideGrowLayer:refreshTap()
    local mainConfig = self.mainConfig[self.cur1LevelTap]
    self.curTapIdsGroup = GuideGrowCtl:getGuideGrowTabList(mainConfig)
    
    --更新选择的icon
    if table.isNilOrEmpty(self.curTapIdsGroup) then return end
    self:setTapBtnSelect(self.cur2LevelTapSelectId,false)
    self.cur2LevelTap = 1
    self.cur2LevelTapSelectId = self.curTapIdsGroup[1][1]
    self:setTapBtnSelect(self.cur2LevelTapSelectId,true)
  
    local num = #self.curTapIdsGroup
    local listSize =self.ui.m_nodeTap:getContentSize()
    local function createFunc(index)
        local cell = Drequire("game.GuideGrow.GuideGrowTap"):create(listSize)
        if cell then 
            cell:refreshCell(self.curTapIdsGroup[index+1])
        end
        return cell
    end
    local function refreshFunc(cell, index)
        if cell then
            cell:refreshCell(self.curTapIdsGroup[index+1])
        end
    end
    local function cellMoveEvent(cell, index)
        --self.curIdx[type] = index %num +1
        self.cur2LevelTap = index %num +1
        if self.selectSpr then 
           self.selectSpr:setPosition(ccp((self.cur2LevelTap-1)*OFFSET_X,0))
        end
        if cell then
            cell:refreshCell(self.curTapIdsGroup[index+1])
        end
    end
  
    --TableViewPage 
    if not self.TBTap then
        self.TBTap = require("game.utility.TableViewCircle").new({
            size = listSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellMoveEvent = cellMoveEvent,
            cellNum     = num,
            cellSize    = listSize,
        })
        self.ui.m_nodeTap:addChild( self.TBTap)
      
    else
        self.TBTap:resetListByNumChange(num)
    end
    self:refreshAction()
    self:initLine(num)
end
---------------------------------------------------------------------------------------------
--  刷新选项
---------------------------------------------------------------------------------------------
function GuideGrowLayer:refreshSelectTap(ref)
    if ref  and ref:getCString() then
        local selectTapId = ref:getCString()
        if  self.cur2LevelTapSelectId == selectTapId then 
            return
        end
        self:setTapBtnSelect(selectTapId,true)
        self:setTapBtnSelect(self.cur2LevelTapSelectId,false)
        self.cur2LevelTapSelectId = selectTapId
        --刷新二级tableview,self.TBTap
        local lastTapIndex = self.cur2LevelTap -1
        self.TBTap:reloadData()
        self.TBTap:moveNextCell(lastTapIndex,true)
        self:refreshAction()
    end
end
---------------------------------------------------------------------------------------------
--  初始化线段
---------------------------------------------------------------------------------------------
function GuideGrowLayer:initLine(num)
    self.ui.m_lineNode:setVisible(num > 1)
    self.ui.m_lineNode:removeAllChildren()
    self.selectSpr = nil
    if  num <= 1 then
        return
    end
    local width = (num - 1)*OFFSET_X 
    for i=1,num do
        local bg = CCLoadSprite:createSprite("icon_yebiao.png")
        bg:setPosition(ccp((i-1)*OFFSET_X,0))
        self.ui.m_lineNode:addChild(bg)
    end
    self.ui.m_lineNode:setPositionX( - width/2)
    local selectSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
    self.ui.m_lineNode:addChild(selectSpr)
    selectSpr:setPosition(ccp(0,0))
    self.selectSpr = selectSpr
end
---------------------------------------------------------------------------------------------
--  创建三级TableView
---------------------------------------------------------------------------------------------
function GuideGrowLayer:refreshAction()
    self.tapConfig =  GuideGrowCtl:getGuideGrowTabConfigById(self.cur2LevelTapSelectId)
    --刷新半身像和描述
    local sf = CCLoadSprite:call("getSF",  self.tapConfig.pic..".png") 
    if sf then
        self.ui.m_sprPic:setSpriteFrame(sf) 
    end
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprPic, 200, true)
    self.ui.m_lbDesc:setString(getLang(self.tapConfig.des))
    self.ui.m_lbTitleDesc:setString(getLang(self.tapConfig.name))

    local size = self.ui.m_lbDesc:getContentSize()
    local width = size.width
    if width > 300 then
        self.ui.m_lbDesc:setDimensions(300,0)
        width = 300
    end
    local height = size.height < 56 and 106 or size.height + 50
    --创建tableView
    self.actionIdGroup = GuideGrowCtl:getGuideGrowActionList(self.tapConfig)
    if table.isNilOrEmpty( self.actionIdGroup) then return end
    local cell = Drequire("game.GuideGrow.GuideGrowAction")
    local listViewSize = self.ui.m_nodeAction:getContentSize()
    local function touchFunc(cell)
    end
    local function createFunc(index)  
        return cell:create( self.actionIdGroup[index+1],self.tapConfig.type)
    end

    local function refreshFunc(cell, index)	  
        cell:refreshCell( self.actionIdGroup[index+1],self.tapConfig.type)           
    end
    local function cellSizeFunc(view, index)
        if self.tapConfig.type == "1" then
            return CCSize(640,160)
        else
            return CCSize(640,130)
        end
       
    end
    local function numFunc()
        return # self.actionIdGroup
    end
    if  not self.TBAction then
        self.TBAction = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = numFunc,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc
        })
        self.ui.m_nodeAction:addChild(self.TBAction)  
    else
        self.TBAction:reloadData()
    end
end
---------------------------------------------------------------------------------------------
--  onClickHideBtn 点击隐藏
---------------------------------------------------------------------------------------------
function GuideGrowLayer:onClickHideBtn()
    self.isHideBtn = not self.isHideBtn
    self.ui.m_sprHideBtn:setVisible(self.isHideBtn)
end
---------------------------------------------------------------------------------------------
--  onClickCloseTalk 点击关闭对话
---------------------------------------------------------------------------------------------
function GuideGrowLayer:onClickCloseTalk()
    self.isCloseTalk =  not self.isCloseTalk
    self.ui.m_sprCloseTalk:setVisible(self.isCloseTalk)
    GuideGrowCtl:setLocalRecord(GuideGrowCtl:getLocalKeyCloseTalk(),self.isCloseTalk)
end
---------------------------------------------------------------------------------------------
--  设置tab选项
---------------------------------------------------------------------------------------------
function GuideGrowLayer:setTapBtnSelect(tapId,isSelect)
    local curConfig =  GuideGrowCtl:getGuideGrowTabConfigById(tapId)
    if curConfig then 
        curConfig.isSelect = isSelect
    end
end
---------------------------------------------------------------------------------------------
--  设置中部按钮选项
---------------------------------------------------------------------------------------------
function GuideGrowLayer:setMainBtnSelect(index,isSelect)
    self.mainConfig = GuideGrowCtl:getGuideGrowMainConfig()
    local curConfig = self.mainConfig[index]
    if curConfig then
        curConfig.isSelect = isSelect
    end
end
---------------------------------------------------------------------------------------------
--  进入视图
---------------------------------------------------------------------------------------------
function GuideGrowLayer:onEnter() 
    registerScriptObserver(self, self.refreshSelectTap, "GuideGrowTapIcon_select")
end
---------------------------------------------------------------------------------------------
--  离开视图
---------------------------------------------------------------------------------------------
function GuideGrowLayer:onExit()
    self:setMainBtnSelect(self.cur1LevelTap,false)
    self:setTapBtnSelect(self.cur2LevelTapSelectId,false)
    unregisterScriptObserver(self, "GuideGrowTapIcon_select")
    --退出界面时，同步记录本地数据
    GuideGrowCtl:setLocalRecord(GuideGrowCtl:getLocalKeyHideBtn(),self.isHideBtn)
end
return GuideGrowLayer