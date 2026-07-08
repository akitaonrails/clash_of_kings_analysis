--@author:MM
--@author:2017.03.01

--#pre
local Drequire = Drequire
local Dprint = Dprint

--#class
local SampleSubCell = class("SampleSubCell", function() return cc.Layer:create() end)

--#field

--#function

--如果cell需要注册touch事件，就在这里写。以后编辑器会提供选项，从而自动在_ui里生成touch代码，之前自己写过的就不勾选即可。
--idx:索引，0开始，随意使用。
--create函数每个cell只会执行一次。
function SampleSubCell:create(idx)
    local cell = SampleSubCell.new()
    Drequire("game.sample.SampleSubCell_ui"):create(cell)
    return cell
end

--info:前面SampleSubView里self.ui:setTableViewDataSource("m_pTableView6", data)所传进来的data中的单个数据。
--idx:索引，0开始，随意使用。
--自行解释info即可刷新cell界面。
function SampleSubCell:refreshCell(info, idx) 
    self.ui.m_pLabelTTF2:setString(info.seq)
end

return SampleSubCell

