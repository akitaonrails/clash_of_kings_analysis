-- 编队保存二次选择弹框
local MarchFormationSaveView = class('MarchFormationSaveView', PopupBaseView)
local MarchFormationSaveCell = class('MarchFormationSaveCell', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')

function MarchFormationSaveView:create()
    local view = MarchFormationSaveView.new()
    CCBLoadFile('MarchFormationSaveView', view)
    if view:initView() then
        return view
    end
end

function MarchFormationSaveView:initView()
    if not self:init(true, 1) then
        return false
    end
    registerNodeEventHandler(self)
    self.scrollView = Utils.createScrollView(self.m_nodeList)
    --190055=选择
    self.m_selTipLabel:setString(getLang('190055'))

    self:updateView()
    return true
end

function MarchFormationSaveView:updateView()
    local formationCount = GgetFormationCount()
    local height = 0
    local viewSize = self.scrollView:getViewSize()
    local root = cc.Node:create()
    self.scrollView:addChild(root)
    for index = 1, formationCount do
        local cell = MarchFormationSaveCell:create(index)
        local x = (index-1)%2*viewSize.width/2
        local y = (math.floor((index-1)/2)+1)*cell:getContentSize().height
        root:addChild(cell)
        cell:setPosition(ccp(x, -y))
        height = y
    end
    root:setPositionY(height)
    local contentSize = cc.size(viewSize.width, height)
    self.scrollView:setContentSize(contentSize)

    Utils.reloadScrollView(self.scrollView)
end

function MarchFormationSaveView:onClickClose()
    self:call('closeSelf')
end

function MarchFormationSaveView:onEnter()
    registerScriptObserver(self, self.onClickClose, 'msg_selectSaveIndex')
end

function MarchFormationSaveView:onExit()
    unregisterScriptObserver(self, 'msg_selectSaveIndex')
end

---------MarchFormationSaveCell----------
function MarchFormationSaveCell:create(index)
    local cell = MarchFormationSaveCell.new()
    CCBLoadFile('MarchFormationSaveCell', cell)
    cell:initView(index)
    return cell
end

function MarchFormationSaveCell:initView(index)
    self.m_index = index
    --4249051=编队{0}
    self.m_marchLabel1:setString(getLang('4249051', index))
end

function MarchFormationSaveCell:onClickBtnSelMarch1()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(self.m_index)), "index")
    postNotification('msg_selectSaveIndex', dict)
end

return MarchFormationSaveView