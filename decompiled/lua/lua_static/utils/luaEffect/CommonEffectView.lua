local CommonEffectView = class("CommonEffectView", PopupBaseView)
local CommonEffectViewCell =  class("CommonEffectView", cc.TableViewCell)
local CommonParticle = Drequire("utils.luaEffect.CommonParticle")
local CommonShader = Drequire("utils.luaEffect.CommonShader")
function CommonEffectView:create()
    local view = CommonEffectView.new()
    Drequire("game.TenKingdoms.TenKingdomsMainView_ui"):create(view, 0)
    if view:initView() then return view end
end

function CommonEffectView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "effecttest_face")
    self.curTag = 1
    self.data = {}
end

function CommonEffectView:initView()
    self:setTitleName(getLang("预览"))
    local title = {"粒子","shader","无"}
    for i=1,3 do
        self.ui["m_pageBtn"..i]:setEnabled(i ~= self.curTag)
        CCCommonUtilsForLua:setButtonTitle( self.ui["m_pageBtn"..i],title[i])
    end
    self:initTableView()
    self:refreshUI()
    return true
end
function CommonEffectView:down()
    
end
function CommonEffectView:initTableView( )
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_listNode:addChild(self.m_tableView)
end
function CommonEffectView:getData()
    if  self.data[self.curTag] then
        return self.data[self.curTag]  
    end
    self.data[self.curTag] = self["getData"..self.curTag](self)
    return self.data[self.curTag]
end
function CommonEffectView:getData1()
    local parConfig =  CommonParticle:getCommonParFunc()
    local data = {}
    for k,v in pairs(parConfig) do
        table.insert(data,k)
    end
    return data
end
function CommonEffectView:getData2()
    local data = {}
    local shaderConfig =  CommonShader:getCommonShaderFunc()
        for k,v in pairs(shaderConfig) do
        table.insert(data,k)
    end
    return data
end
function CommonEffectView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self:getData()) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self:getData() then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = CommonEffectViewCell:create() 
    end
   
    cell:refreshCell(self:getData()[luaIdx], self.curTag)
    return cell
end

function CommonEffectView:numberOfCellsInTableView()
    local data = self:getData()
    return data and math.ceil(#data / 2) 
end

function CommonEffectView:numberOfGridsInCell()
    return 2
end

function CommonEffectView:gridSizeForTable()
    return 320, 150
end

function CommonEffectView:refreshUI()
    for i=1,3 do
        self.ui["m_pageBtn"..i]:setEnabled(i ~= self.curTag)
       
    end
   if self.m_tableView then
      self.m_tableView:reloadData()
   end 
end
function CommonEffectView:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
        
    end
end
function CommonEffectViewCell:create()
    local view = CommonEffectViewCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"CommonEffectViewCell.ccbi",1,nil,true,{})
    return view
end

function CommonEffectViewCell:refreshCell(index,type)
    self.ui.m_parent1:removeAllChildren()
    self.ui.m_parent2:removeAllChildren()
    if type == 2 then
        self:refreshShader(index)
        return
    end
   utils.createParByIndex(index,self.ui.m_parent1,self.ui.m_parent2)
   self.ui.m_lbName:setString(index)
    local sf = CCLoadSprite:call("getSF", "example"..index..".png")
    self.ui.m_sprExample:setVisible(sf ~= nil)
    self.ui.m_sprExample:setSpriteFrame(sf)
end
function CommonEffectViewCell:refreshShader(index)
    self.ui.m_sprExample:setVisible(false)
    self.ui.m_lbName:setString(index)
    CCLoadSprite:call("doResourceByCommonIndex",208, true)
    local sf = CCLoadSprite:call("getSF", "CN.png")
   
    utils.createShaderByIndex(index,{sf},self.ui.m_parent1)
end
return CommonEffectView
