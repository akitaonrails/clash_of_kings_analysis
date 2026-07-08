--永夜马戏团 礼包界面
local NCCircusLibaoNodeSuper = Drequire("game.LiBao.LibaoPusher.LibaoPusherLibaoPart")
local NCCircusLibaoNode = class("NCCircusLibaoNode",NCCircusLibaoNodeSuper)
function NCCircusLibaoNode:create( libaoIds )  
   
    local view = NCCircusLibaoNode.new()
    view.m_libaoIds = libaoIds
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    if view.m_FirstSign then
        view.m_FirstSign:setVisible(false)
    end
    view.m_pageNode:setVisible(false)
    view:handleTouched()
    return view
end
function NCCircusLibaoNode:handleTouched()
    local tblView = self.m_tableView
    tblView.param.cellTouchedEvent = nil
end
function NCCircusLibaoNode:getLibaoViewPath(  )
    return "game.NightCity.dockCity.NCCircusLibaoCell"
end

function NCCircusLibaoNode:setSomeUIVisible(is)
    self.m_turnNode:setVisible(is)
    local tblView = self.m_tableView
    tblView:setTableTouchEnabled(is)
   
    local tblViewCell1 = tblView:getContainer():getChildren()[1]
    tblViewCell1:setSomeUIVisible(is)
  
end

return NCCircusLibaoNode