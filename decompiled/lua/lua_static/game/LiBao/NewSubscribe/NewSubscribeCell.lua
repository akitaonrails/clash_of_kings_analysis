-- @Author:fenghaibin 
-- @Date: 2020-04-02
-- @Description: 新订阅功能 属性cell
local NewSubscribeCell = class("NewSubscribeCell", cc.TableViewCell)
function NewSubscribeCell:create()
    local cell = NewSubscribeCell.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"NewSubscribeCell.ccbi",0,viewSize,true)
    if cell:initView() then
    	return cell
    end
end

function NewSubscribeCell:initView()
    return true
end

function NewSubscribeCell:refreshCell( info, idx)
    self.info = info
    if table.isNilOrEmpty(self.info) then
        return
    end
    self.ui.m_desTxt:setString(info.dialogTxt)
    local sf = utils.getSafeSpriteFrame( info.icon, "blankFrame.png" )
	self.ui.m_icon:setSpriteFrame(sf)
end

return NewSubscribeCell