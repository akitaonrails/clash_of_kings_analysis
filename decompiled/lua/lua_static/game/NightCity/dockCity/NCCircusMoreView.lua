--永夜马戏团 更多界面
local NCCircusMoreView = class('NCCircusMoreView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')
local LibaoCommonView = Drequire("game.LiBao.LibaoCommonView")
local NCCircusMoreCell =  class("NCCircusMoreCell", function () return CCTableViewCell:new() end)

function NCCircusMoreView:create(dataList,title)
    local view = NCCircusMoreView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCCircusMoreView.ccbi",0,nil,true,
        {"onClickClose"})
    if view:initView(dataList,title) then
        return view
    end
end

function NCCircusMoreView:initView(dataList,title)
    self.dataList = dataList

    self:setTableview()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang("190015"))
    
    self.ui.m_lbTitle:setString(title)
    return true
end

function NCCircusMoreView:setTableview()
    local listViewSize = self.ui.m_infoList:getContentSize()
    local function createFunc(index)
        local cell = NCCircusMoreCell:create()
        cell:refreshCell(self.dataList[index + 1])
        return cell
    end

    local function refreshFunc(cell, index)
      
        cell:refreshCell(self.dataList[index + 1])
    end

    
    local function _numFunc()
        return #self.dataList
    end
    self.m_itemListView = require("game.utility.TableViewExt").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionVertical,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        numFunc     = _numFunc,
        cellSize    = cc.size(400,65),
    })

    self.ui.m_infoList:addChild(self.m_itemListView)

end

function NCCircusMoreView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function NCCircusMoreView:onEnter()
   
end

function NCCircusMoreView:onExit()
 
end
----------------------------
function NCCircusMoreCell:create()
    local cell = NCCircusMoreCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"NCCircusMoreCell.ccbi",0,nil,true, {})
    return cell
end
function NCCircusMoreCell:refreshCell(info,idx)
    LibaoCommonFunc.createItemInfoShow({type = info.type,itemId = info.itemId}, self.ui.m_nodeItem, 76, nil, nil, nil, true)
    self.ui.m_lbItemNum:setString(info.num)
    self.ui.m_lbName:setString(getLang(CCCommonUtilsForLua:getPropById(tostring(info.itemId), "name")))
   
end
return NCCircusMoreView