const search = document.querySelector('#search')
const supplier = document.querySelector('#supplier')
const sort = document.querySelector('#sort')
const list = document.querySelector('#items')
const cards = Array.from(list.children)
const saved = new URLSearchParams(sessionStorage.getItem('shoe-filters') || '')
search.value = saved.get('q') || ''
supplier.value = saved.get('supplier') || ''
sort.value = saved.get('sort') || ''

function showProducts() {
  const words = search.value.toLowerCase().trim().split(/\s+/)
  let count = 0
  cards.sort((a, b) => {
    const difference = Number(a.dataset.stock) - Number(b.dataset.stock)
    if (sort.value === 'up' && difference) return difference
    if (sort.value === 'down' && difference) return -difference
    return Number(a.dataset.id) - Number(b.dataset.id)
  })
  for (const card of cards) {
    const text = card.dataset.search.toLowerCase()
    const matches = words.every(word => text.includes(word))
    card.hidden = !matches || (supplier.value !== '' && supplier.value !== card.dataset.supplier)
    if (!card.hidden) count++
    list.append(card)
  }
  document.querySelector('#count').textContent = 'Товаров: ' + count
  document.querySelector('#no-results').hidden = count !== 0
  sessionStorage.setItem('shoe-filters', new URLSearchParams({q: search.value, supplier: supplier.value, sort: sort.value}))
}

search.addEventListener('input', showProducts)
supplier.addEventListener('change', showProducts)
sort.addEventListener('change', showProducts)
showProducts()
