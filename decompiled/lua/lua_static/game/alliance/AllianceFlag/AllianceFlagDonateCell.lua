
---联盟旗帜捐献cell
local AllianceFlagDonateCell = class("AllianceFlagDonateCell", function()
    return CCTableViewCell:new() 
end)

function AllianceFlagDonateCell:create()
    local view = AllianceFlagDonateCell.new()
    Drequire("game.alliance.AllianceFlag.AllianceFlagDonateCell_ui"):create(view, 0)
    view.ctrl = require("game.alliance.AllianceFlag.AllianceFlagMgr").getInstance()
    return view
end
function AllianceFlagDonateCell:refreshCell(info, idx)
      
   self.ui.m_nameLabel:setString(info.name)
   self.ui.m_picNode:removeAllChildren()
   local picSp = CCLoadSprite:createSprite(info.pic)
   
   CCCommonUtilsForLua:call("setSpriteMaxSize", picSp, 50, true)
   self.ui.m_picNode:addChild(picSp)
    --创建滑动条
    self.selectNode = Drequire("game.FestivalActivities.SixAnniversary.FestivalActBatchSelectNode"):create({editBg = "frame_3.png",maxNum = info.max ,minNum = 0, changeVCallback = function (num)
        self.ctrl.donateNum[info.id] = num
    end
  },"AllianceFlagBatchNode.ccbi")

    if self.selectNode then
        self.ui.m_nodeSelectNode:removeAllChildren()
        self.ui.m_nodeSelectNode:addChild(self.selectNode)
    end
end


function AllianceFlagDonateCell:onEnter()
end
function AllianceFlagDonateCell:onExit()
end

return AllianceFlagDonateCell