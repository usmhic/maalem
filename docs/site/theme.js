// A booking slid along the rule. The amounts are the default fees: the customer pays 5% on top of
// the price, the professional leaves 10%, on a job of 250 MAD.
{
  const job = document.querySelector('.job');
  if (job) {
    const input = job.querySelector('input');
    const stops = [...job.querySelectorAll('.stop > div')];
    const amounts = [...job.querySelectorAll('.money b')];
    const names = JSON.parse(input.dataset.names);
    // What the customer has paid, what Maalem holds, what the professional has received.
    const money = [
      [0, 0, 0],
      [0, 0, 0],
      [262.5, 262.5, 0],
      [262.5, 262.5, 0],
      [262.5, 37.5, 225],
    ];
    const holder = [null, null, 1, 1, 2];
    const format = new Intl.NumberFormat(`${document.documentElement.lang}-MA-u-nu-latn`, {
      style: 'currency',
      currency: 'MAD',
    });
    const draw = () => {
      const at = Number(input.value);
      stops.forEach((stop, i) => (stop.hidden = i !== at));
      amounts.forEach((amount, i) => {
        amount.textContent = format.format(money[at][i]);
        amount.parentElement.classList.toggle('on', holder[at] === i);
      });
      input.setAttribute('aria-valuetext', names[at]);
    };
    input.addEventListener('input', draw);
    draw();
  }
}
